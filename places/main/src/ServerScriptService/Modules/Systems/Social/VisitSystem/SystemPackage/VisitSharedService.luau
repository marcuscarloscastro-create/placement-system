--!strict

const Charm = require("@game/ReplicatedStorage/Packages/Charm")

const VisitTypes = require("./VisitTypes")

local Module = {}
Module.__index = Module

-- Every cafe owner on the server, by UserId as a string. The server writes
-- it; clients receive it under the "VisitBoard" key.
const getBoard, setBoard = Charm.signal({} :: { [string]: VisitTypes.BoardRow? })

Module.getBoard = getBoard
Module._setBoard = setBoard

return Module
