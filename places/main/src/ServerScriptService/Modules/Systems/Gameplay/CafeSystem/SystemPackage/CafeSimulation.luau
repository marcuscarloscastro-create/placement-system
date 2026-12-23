--!strict

const CafeRoute = require("./CafeRoute")
const CafeTypes = require("./CafeTypes")
const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)

-- Studs a second.
const CUSTOMER_SPEED = 6
const KITTEN_SPEED = 7
-- Seconds, before a kitten's work speed divides them.
const PREPARE_SECONDS = 2.5
const EATING_SECONDS = 5
const MIN_ORDER_PRICE = 10
const MAX_ORDER_PRICE = 20
-- The first customers arrive this many seconds after the cafe opens, so a
-- new player sees the cafe busy right away.
const OPENING_ARRIVALS = { 2, 5, 8 }

type Customer = CafeTypes.Customer
type Geometry = CafeTypes.Geometry
type KittenTask = CafeTypes.KittenTask

export type Delivery = {
	KittenId: string,
	OrderPrice: number,
	Seat: number,
}

-- A kitten working in the cafe, as the owner's data lists it.
export type Worker = {
	Id: string,
	BreedId: string,
}

local Simulation = {}
Simulation.__index = Simulation

export type Simulation = typeof(setmetatable(
	{} :: {
		_Geometry: Geometry,
		_Random: Random,
		_Customers: { [string]: Customer? },
		_Kittens: { [string]: KittenTask? },
		_NextCustomerId: number,
		_Arrivals: { number },
		_NextArrivalAt: number,
		_SeatCount: number,
		_PriceMultiplier: number,
		_ArrivalMultiplier: number,
	},
	Simulation
))

local Module = {}

--[[
	Seconds between customers for a cafe whose working kittens add up to this
	much cuteness: cuter cafes draw customers faster, down to a floor.
]]
function Module.getArrivalSeconds(totalCuteness: number): number
	return math.clamp(10 / (1 + totalCuteness / 8), 2, 10)
end

function Module.new(geometry: Geometry, seatCount: number, now: number): Simulation
	const arrivals = {}
	for _, delay in OPENING_ARRIVALS do
		table.insert(arrivals, now + delay)
	end
	return setmetatable({
		_Geometry = geometry,
		_Random = Random.new(),
		_Customers = {},
		_Kittens = {},
		_NextCustomerId = 1,
		_Arrivals = arrivals,
		_NextArrivalAt = now + OPENING_ARRIVALS[#OPENING_ARRIVALS] + 4,
		_SeatCount = math.min(seatCount, #geometry.Seats),
		_PriceMultiplier = 1,
		_ArrivalMultiplier = 1,
	}, Simulation)
end

local function walkSeconds(from: Vector3, to: Vector3, speed: number): number
	return (to - from).Magnitude / speed
end

local function customerWalkSeconds(geometry: Geometry, seat: Vector3): number
	return CafeRoute.getLength(CafeRoute.toSeat(geometry, seat)) / CUSTOMER_SPEED
end

function Simulation._freeSeat(self: Simulation): number?
	const taken = {}
	for _, customer in self._Customers do
		if customer then
			taken[customer.Seat] = true
		end
	end
	for seat = 1, self._SeatCount do
		if not taken[seat] then
			return seat
		end
	end
	return nil
end

function Simulation._spawnCustomer(self: Simulation, now: number): boolean
	const seat = self:_freeSeat()
	if not seat then
		return false
	end
	const id = tostring(self._NextCustomerId)
	self._NextCustomerId += 1
	self._Customers[id] = {
		Look = self._Random:NextInteger(1, #CafeTypes.CustomerLooks),
		Seat = seat,
		State = "Arriving",
		StartedAt = now,
		Until = now + customerWalkSeconds(self._Geometry, self._Geometry.Seats[seat]),
		OrderPrice = math.floor(
			self._Random:NextInteger(MIN_ORDER_PRICE, MAX_ORDER_PRICE) * self._PriceMultiplier + 0.5
		),
	}
	return true
end

function Simulation._syncWorkers(self: Simulation, workers: { Worker }, now: number)
	const isWorking = {}
	const takenSpots = {}
	for _, worker in workers do
		isWorking[worker.Id] = true
	end
	for kittenId, job in self._Kittens do
		if job and not isWorking[kittenId] then
			-- A kitten taken off work mid-order leaves its customer waiting
			-- for another kitten.
			self._Kittens[kittenId] = nil
		elseif job then
			takenSpots[job.Spot] = true
		end
	end
	for _, worker in workers do
		if not self._Kittens[worker.Id] then
			local spot = 1
			while takenSpots[spot] do
				spot += 1
			end
			takenSpots[spot] = true
			self._Kittens[worker.Id] = {
				BreedId = worker.BreedId,
				Spot = math.min(spot, #self._Geometry.KittenSpots),
				State = "Idle",
				StartedAt = now,
				Until = now,
			}
		end
	end
end

function Simulation._isClaimed(self: Simulation, customerId: string): boolean
	for _, job in self._Kittens do
		if job and job.CustomerId == customerId then
			return true
		end
	end
	return false
end

-- The longest-waiting customer no kitten is serving yet.
function Simulation._nextWaitingCustomer(self: Simulation): string?
	local bestId: string? = nil
	local bestSince = math.huge
	for id, customer in self._Customers do
		if
			customer
			and customer.State == "Waiting"
			and customer.StartedAt < bestSince
			and not self:_isClaimed(id)
		then
			bestId = id
			bestSince = customer.StartedAt
		end
	end
	return bestId
end

function Simulation._stepKitten(
	self: Simulation,
	kittenId: string,
	job: KittenTask,
	now: number,
	deliveries: { Delivery }
): KittenTask
	const geometry = self._Geometry
	const speed = KITTEN_SPEED * KittenCatalog.getWorkSpeed(job.BreedId)
	const spot = geometry.KittenSpots[job.Spot]
	const customer = job.CustomerId and self._Customers[job.CustomerId]

	if job.State ~= "Idle" and job.State ~= "Returning" and not customer then
		-- The customer is gone (the cafe reset), so head back.
		return {
			BreedId = job.BreedId,
			Spot = job.Spot,
			State = "Returning",
			StartedAt = now,
			Until = now + walkSeconds(geometry.Counter, spot, speed),
		}
	end

	if job.State == "Idle" then
		const customerId = self:_nextWaitingCustomer()
		if not customerId then
			return job
		end
		return {
			BreedId = job.BreedId,
			Spot = job.Spot,
			State = "ToCounter",
			StartedAt = now,
			Until = now + walkSeconds(spot, geometry.Counter, speed),
			CustomerId = customerId,
		}
	end

	if now < job.Until then
		return job
	end

	if job.State == "ToCounter" then
		return {
			BreedId = job.BreedId,
			Spot = job.Spot,
			State = "Preparing",
			StartedAt = now,
			Until = now + PREPARE_SECONDS / KittenCatalog.getWorkSpeed(job.BreedId),
			CustomerId = job.CustomerId,
		}
	elseif job.State == "Preparing" then
		const seat = geometry.Seats[(customer :: Customer).Seat]
		return {
			BreedId = job.BreedId,
			Spot = job.Spot,
			State = "ToCustomer",
			StartedAt = now,
			Until = now + walkSeconds(geometry.Counter, seat, speed),
			CustomerId = job.CustomerId,
		}
	elseif job.State == "ToCustomer" then
		const served = customer :: Customer
		table.insert(deliveries, {
			KittenId = kittenId,
			OrderPrice = served.OrderPrice,
			Seat = served.Seat,
		})
		self._Customers[job.CustomerId :: string] = {
			Look = served.Look,
			Seat = served.Seat,
			State = "Eating",
			StartedAt = now,
			Until = now + EATING_SECONDS,
			OrderPrice = served.OrderPrice,
		}
		return {
			BreedId = job.BreedId,
			Spot = job.Spot,
			State = "Returning",
			StartedAt = now,
			Until = now + walkSeconds(geometry.Seats[served.Seat], spot, speed),
		}
	else
		return {
			BreedId = job.BreedId,
			Spot = job.Spot,
			State = "Idle",
			StartedAt = now,
			Until = now,
		}
	end
end

function Simulation._stepCustomer(self: Simulation, customer: Customer, now: number): Customer?
	if customer.State == "Waiting" or now < customer.Until then
		return customer
	end
	if customer.State == "Arriving" then
		return {
			Look = customer.Look,
			Seat = customer.Seat,
			State = "Waiting",
			StartedAt = now,
			Until = now,
			OrderPrice = customer.OrderPrice,
		}
	elseif customer.State == "Eating" then
		const seat = self._Geometry.Seats[customer.Seat]
		return {
			Look = customer.Look,
			Seat = customer.Seat,
			State = "Leaving",
			StartedAt = now,
			Until = now + customerWalkSeconds(self._Geometry, seat),
			OrderPrice = customer.OrderPrice,
		}
	else
		return nil
	end
end

--[[
	Advances the cafe to `now` and returns the orders delivered since the last
	step. Workers are the owner's working kittens; totalCuteness sets how
	often customers come.
]]
function Simulation.Step(
	self: Simulation,
	now: number,
	workers: { Worker },
	totalCuteness: number
): { Delivery }
	self:_syncWorkers(workers, now)

	while #self._Arrivals > 0 and self._Arrivals[1] <= now do
		if not self:_spawnCustomer(now) then
			break
		end
		table.remove(self._Arrivals, 1)
	end
	if now >= self._NextArrivalAt then
		self:_spawnCustomer(now)
		self._NextArrivalAt = now
			+ math.max(Module.getArrivalSeconds(totalCuteness) / self._ArrivalMultiplier, 1.5)
	end

	for id, customer in self._Customers do
		if customer then
			self._Customers[id] = self:_stepCustomer(customer, now)
		end
	end

	const deliveries = {}
	for kittenId, job in self._Kittens do
		if job then
			self._Kittens[kittenId] = self:_stepKitten(kittenId, job, now, deliveries)
		end
	end
	return deliveries
end

--[[
	Applies the owner's cafe upgrades: how many seats customers may use, how
	much more an order costs, and how much faster customers arrive. Customers
	already seated stay seated when seats shrink.
]]
function Simulation.SetUpgrades(
	self: Simulation,
	seatCount: number,
	priceMultiplier: number,
	arrivalMultiplier: number
)
	self._SeatCount = math.min(seatCount, #self._Geometry.Seats)
	self._PriceMultiplier = priceMultiplier
	self._ArrivalMultiplier = arrivalMultiplier
end

function Simulation.GetCustomers(self: Simulation): { [string]: Customer? }
	return table.clone(self._Customers)
end

function Simulation.GetKittens(self: Simulation): { [string]: KittenTask? }
	return table.clone(self._Kittens)
end

return Module
