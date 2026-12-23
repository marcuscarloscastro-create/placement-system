--!strict

local Module = {}

-- Client to server. Each returns whether it worked.
-- (kittenId): the kitten starts following the player; any other follower rests.
Module.FollowKitten = script.FollowKitten :: RemoteFunction
-- (kittenId): the following kitten goes back to resting.
Module.UnfollowKitten = script.UnfollowKitten :: RemoteFunction

return Module
