local environment = _G
if type(getgenv) == "function" then
    local ok, result = pcall(getgenv)
    if ok and type(result) == "table" then
        environment = result
    end
end

local existingLibrary = environment.__TopBarHubLibrary
if type(existingLibrary) == "table" and type(existingLibrary.IsAlive) == "function" then
    local ok, alive = pcall(existingLibrary.IsAlive, existingLibrary)
    if ok and alive then
        return existingLibrary
    end
end

local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local localPlayer = Players.LocalPlayer
local ICON_SPEC = { mode = "Text", value = "H" }

local cachedIcon
local function ensureIcon()
    if cachedIcon then
        return cachedIcon
    end
    local __hubRuntime = {
        alive = true,
        stopped = false,
        connections = setmetatable({}, { __mode = "k" }),
        tasks = {},
    }
    local function __hubStopRuntime()
        if __hubRuntime.stopped then
            return
        end
        __hubRuntime.stopped = true
        __hubRuntime.alive = false
        for connection in pairs(__hubRuntime.connections) do
            pcall(function()
                connection:Disconnect()
            end)
            __hubRuntime.connections[connection] = nil
        end
        local running = coroutine.running()
        for thread in pairs(__hubRuntime.tasks) do
            if thread ~= running then
                pcall(task.cancel, thread)
            end
            __hubRuntime.tasks[thread] = nil
        end
    end
    local function __hubConnect(signal, callback)
        local connection = signal:Connect(function(...)
            if __hubRuntime.alive then
                callback(...)
            end
        end)
        __hubRuntime.connections[connection] = true
        return connection
    end
    local function __hubSchedule(schedule, callback, ...)
        local args = table.pack(...)
        local thread
        local finished = false
        thread = schedule(function()
            local ok, err = pcall(function()
                if __hubRuntime.alive then
                    callback(table.unpack(args, 1, args.n))
                end
            end)
            finished = true
            __hubRuntime.tasks[coroutine.running()] = nil
            if thread then
                __hubRuntime.tasks[thread] = nil
            end
            if not ok then
                warn("[TopBarHub] Bundled task failed:", err)
            end
        end)
        if not finished then
            __hubRuntime.tasks[thread] = true
        end
        return thread
    end
    local function __hubDefer(callback, ...)
        return __hubSchedule(task.defer, callback, ...)
    end
    local function __hubSpawn(callback, ...)
        return __hubSchedule(task.spawn, callback, ...)
    end
    local function __hubDelay(seconds, callback, ...)
        local args = table.pack(...)
        local thread
        local finished = false
        thread = task.delay(seconds, function()
            local ok, err = pcall(function()
                if __hubRuntime.alive then
                    callback(table.unpack(args, 1, args.n))
                end
            end)
            finished = true
            __hubRuntime.tasks[coroutine.running()] = nil
            if thread then
                __hubRuntime.tasks[thread] = nil
            end
            if not ok then
                warn("[TopBarHub] Bundled delayed task failed:", err)
            end
        end)
        if not finished then
            __hubRuntime.tasks[thread] = true
        end
        return thread
    end

    local ok, result = pcall(function()
 
local __BUNDLED_MODULES = {}

__BUNDLED_MODULES["Packages/GoodSignal"] = function()
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
local freeRunnerThread = nil

 
 
 
 
 
local function acquireRunnerThreadAndCallEventHandler(fn, ...)
	local acquiredRunnerThread = freeRunnerThread
	freeRunnerThread = nil
	fn(...)
	 
	freeRunnerThread = acquiredRunnerThread
end

 
 
 
local function runEventHandlerInFreeThread()
	 
	 
	 
	 
	 
	while true do
		acquireRunnerThreadAndCallEventHandler(coroutine.yield())
	end
end

 
local Connection = {}
Connection.__index = Connection

function Connection.new(signal, fn)
	return setmetatable({
		_connected = true,
		_signal = signal,
		_fn = fn,
		_next = false,
	}, Connection)
end

function Connection:Disconnect()
	self._connected = false

	 
	 
	 
	 
	if self._signal._handlerListHead == self then
		self._signal._handlerListHead = self._next
	else
		local prev = self._signal._handlerListHead
		while prev and prev._next ~= self do
			prev = prev._next
		end
		if prev then
			prev._next = self._next
		end
	end
end
Connection.Destroy = Connection.Disconnect

 
setmetatable(Connection, {
	__index = function(tb, key)
		error(("Attempt to get Connection::%s (not a valid member)"):format(tostring(key)), 2)
	end,
	__newindex = function(tb, key, value)
		error(("Attempt to set Connection::%s (not a valid member)"):format(tostring(key)), 2)
	end
})

 
local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({
		_handlerListHead = false,
	}, Signal)
end

function Signal:Connect(fn)
	local connection = Connection.new(self, fn)
	if self._handlerListHead then
		connection._next = self._handlerListHead
		self._handlerListHead = connection
	else
		self._handlerListHead = connection
	end
	return connection
end

 
 
function Signal:DisconnectAll()
	self._handlerListHead = false
end
Signal.Destroy = Signal.DisconnectAll

 
 
 
 
function Signal:Fire(...)
	local item = self._handlerListHead
	while item do
		if item._connected then
			if not freeRunnerThread then
				freeRunnerThread = coroutine.create(runEventHandlerInFreeThread)
				 
				coroutine.resume(freeRunnerThread)
			end
			task.spawn(freeRunnerThread, item._fn, ...)
		end
		item = item._next
	end
end

 
 
function Signal:Wait()
	local waitingCoroutine = coroutine.running()
	local cn;
	cn = __hubConnect(self, function(...)
		cn:Disconnect()
		task.spawn(waitingCoroutine, ...)
	end)
	return coroutine.yield()
end

 
 
function Signal:Once(fn)
	local cn;
	cn = __hubConnect(self, function(...)
		if cn._connected then
			cn:Disconnect()
		end
		fn(...)
	end)
	return cn
end

 
setmetatable(Signal, {
	__index = function(tb, key)
		error(("Attempt to get Signal::%s (not a valid member)"):format(tostring(key)), 2)
	end,
	__newindex = function(tb, key, value)
		error(("Attempt to set Signal::%s (not a valid member)"):format(tostring(key)), 2)
	end
})

return Signal
end

__BUNDLED_MODULES["Packages/Janitor"] = function()
 
















 
 
 
 
 

local RunService = game:GetService("RunService")
local Heartbeat = RunService.Heartbeat
local function getPromiseReference()
	return false
end

local IndicesReference = newproxy(true)
getmetatable(IndicesReference).__tostring = function()
	return "IndicesReference"
end

local LinkToInstanceIndex = newproxy(true)
getmetatable(LinkToInstanceIndex).__tostring = function()
	return "LinkToInstanceIndex"
end

local METHOD_NOT_FOUND_ERROR = "Object %s doesn't have method %s, are you sure you want to add it? Traceback: %s"
local NOT_A_PROMISE = "Invalid argument #1 to 'Janitor:AddPromise' (Promise expected, got %s (%s))"

local Janitor = {
	IGNORE_MEMORY_DEBUG = true,
	ClassName = "Janitor";
	__index = {
		CurrentlyCleaning = true;
		[IndicesReference] = nil;
	};
}

local TypeDefaults = {
	["function"] = true;
	["Promise"] = "cancel";
	RBXScriptConnection = "Disconnect";
}

function Janitor.new()
	return setmetatable({
		CurrentlyCleaning = false;
		[IndicesReference] = nil;
	}, Janitor)
end

function Janitor.Is(Object)
	return type(Object) == "table" and getmetatable(Object) == Janitor
end

Janitor.is = Janitor.Is

function Janitor.__index:Add(Object, MethodName, Index)
	if Index then
		self:Remove(Index)

		local This = self[IndicesReference]
		if not This then
			This = {}
			self[IndicesReference] = This
		end

		This[Index] = Object
	end

	local objectType = typeof(Object)
	if objectType == "table" and string.match(tostring(Object), "Promise") then
		objectType = "Promise"
		 
		 
	end
	MethodName = MethodName or TypeDefaults[objectType] or "Destroy"
	if type(Object) ~= "function" and not Object[MethodName] then
		warn(string.format(METHOD_NOT_FOUND_ERROR, tostring(Object), tostring(MethodName), debug.traceback(nil :: any, 2)))
	end

	local OriginalTraceback = debug.traceback("")
	self[Object] = {MethodName, OriginalTraceback}
	return Object
end
Janitor.__index.Give = Janitor.__index.Add

 

function Janitor.__index:AddPromise(PromiseObject)
	local Promise = getPromiseReference()
	if Promise then
		if not Promise.is(PromiseObject) then
			error(string.format(NOT_A_PROMISE, typeof(PromiseObject), tostring(PromiseObject)))
		end
		if PromiseObject:getStatus() == Promise.Status.Started then
			local Id = newproxy(false)
			local NewPromise = self:Add(Promise.new(function(Resolve, _, OnCancel)
				if OnCancel(function()
						PromiseObject:cancel()
					end) then
					return
				end

				Resolve(PromiseObject)
			end), "cancel", Id)

			NewPromise:finallyCall(self.Remove, self, Id)
			return NewPromise
		else
			return PromiseObject
		end
	else
		return PromiseObject
	end
end
Janitor.__index.GivePromise = Janitor.__index.AddPromise

 
function Janitor.__index:AddObject(Object)
	local Id = newproxy(false)
	local Promise = getPromiseReference()
	if Promise and Promise.is(Object) then
		if Object:getStatus() == Promise.Status.Started then
			local NewPromise = self:Add(Promise.resolve(Object), "cancel", Id)
			NewPromise:finallyCall(self.Remove, self, Id)
			return NewPromise, Id
		else
			return Object
		end
	else
		return self:Add(Object, false, Id), Id
	end
end

Janitor.__index.GiveObject = Janitor.__index.AddObject

function Janitor.__index:Remove(Index)
	local This = self[IndicesReference]
	if This then
		local Object = This[Index]

		if Object then
			local ObjectDetail = self[Object]
			local MethodName = ObjectDetail and ObjectDetail[1]

			if MethodName then
				if MethodName == true then
					Object()
				else
					local ObjectMethod = Object[MethodName]
					if ObjectMethod then
						ObjectMethod(Object)
					end
				end

				self[Object] = nil
			end

			This[Index] = nil
		end
	end

	return self
end

function Janitor.__index:Get(Index)
	local This = self[IndicesReference]
	if This then
		return This[Index]
	end
	return nil
end

function Janitor.__index:Cleanup()
	if not self.CurrentlyCleaning then
		self.CurrentlyCleaning = nil
		for Object, ObjectDetail in next, self do
			if Object == IndicesReference then
				continue
			end

			 
			local TypeOf = type(Object)
			if TypeOf == "string" or TypeOf == "number" then
				self[Object] = nil
				continue
			end

			local MethodName = ObjectDetail[1]
			local OriginalTraceback = ObjectDetail[2]
			local function warnUser(warning)
				local cleanupLine = debug.traceback("", 3) 
				local addedLine = OriginalTraceback
				warn("Janitor Error".."\n"..tostring(warning).."\n"..cleanupLine..""..addedLine)
			end
			if MethodName == true then
				local success, warning = pcall(Object)
				if not success then
					warnUser(warning)
				end
			else
				local ObjectMethod = Object[MethodName]
				if ObjectMethod then
					local success, warning = pcall(ObjectMethod, Object)
					local isAnInstanceBeingDestroyed = typeof(Object) == "Instance" and ObjectMethod == "Destroy"
					if not success and not isAnInstanceBeingDestroyed then
						warnUser(warning)
					end
				end
			end

			self[Object] = nil
		end

		local This = self[IndicesReference]
		if This then
			for Index in next, This do
				This[Index] = nil
			end

			self[IndicesReference] = {}
		end

		self.CurrentlyCleaning = false
	end
end

Janitor.__index.Clean = Janitor.__index.Cleanup

function Janitor.__index:Destroy()
	self:Cleanup()
	 
	 
end

Janitor.__call = Janitor.__index.Cleanup

local Disconnect = {Connected = true}
Disconnect.__index = Disconnect
function Disconnect:Disconnect()
	if self.Connected then
		self.Connected = false
		self.Connection:Disconnect()
	end
end

function Disconnect:__tostring()
	return "Disconnect<" .. tostring(self.Connected) .. ">"
end

function Janitor.__index:LinkToInstance(Object, AllowMultiple)
	local Connection
	local IndexToUse = AllowMultiple and newproxy(false) or LinkToInstanceIndex
	local IsNilParented = Object.Parent == nil
	local ManualDisconnect = setmetatable({}, Disconnect)

	local function ChangedFunction(_DoNotUse, NewParent)
		if ManualDisconnect.Connected then
			_DoNotUse = nil
			IsNilParented = NewParent == nil

			if IsNilParented then
				coroutine.wrap(function()
					Heartbeat:Wait()
					if not ManualDisconnect.Connected then
						return
					elseif not Connection.Connected then
						self:Cleanup()
					else
						while IsNilParented and Connection.Connected and ManualDisconnect.Connected do
							Heartbeat:Wait()
						end

						if ManualDisconnect.Connected and IsNilParented then
							self:Cleanup()
						end
					end
				end)()
			end
		end
	end

	Connection = __hubConnect(Object.AncestryChanged, ChangedFunction)
	ManualDisconnect.Connection = Connection

	if IsNilParented then
		ChangedFunction(nil, Object.Parent)
	end

	Object = nil
	return self:Add(ManualDisconnect, "Disconnect", IndexToUse)
end

function Janitor.__index:LinkToInstances(...)
	local ManualCleanup = Janitor.new()
	for _, Object in ipairs({...}) do
		ManualCleanup:Add(self:LinkToInstance(Object, true), "Disconnect")
	end

	return ManualCleanup
end

for FunctionName, Function in next, Janitor.__index do
	local NewFunctionName = string.sub(string.lower(FunctionName), 1, 1) .. string.sub(FunctionName, 2)
	Janitor.__index[NewFunctionName] = Function
end

return Janitor
end

__BUNDLED_MODULES["Utility"] = function()
 



 
local Utility = {}
local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer

type ExpectedObject = ((...any) -> ...any) | Instance | ServiceProvider

Utility.Clone = function(object: any)
    local copier
    if type(object) == "function" and type(clonefunction) == "function" then
        copier = clonefunction
    elseif typeof(object) == "Instance" and type(cloneref) == "function" then
        copier = cloneref
    end
    if copier then
        local ok, copy = pcall(copier, object)
        if ok and copy then
            return copy
        end
    end
    return object
end

local lastProtectedParent
Utility.ProtectUI = function(gui: Instance?): Instance?
    local candidates = {}
    if type(gethui) == "function" then
        local ok, hiddenUi = pcall(gethui)
        if ok and typeof(hiddenUi) == "Instance" then
            table.insert(candidates, hiddenUi)
        end
    end
    local coreOk, coreGui = pcall(function()
        return Utility.Clone(game:GetService("CoreGui"))
    end)
    if coreOk and typeof(coreGui) == "Instance" then
        table.insert(candidates, coreGui)
    end
    local player = game:GetService("Players").LocalPlayer
    local playerGui = player and (player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 5))
    if playerGui then
        table.insert(candidates, playerGui)
    end
    if not gui then
        return lastProtectedParent or candidates[1]
    end
    for _, candidate in ipairs(candidates) do
        local ok = pcall(function()
            gui.Parent = candidate
        end)
        if ok and gui.Parent == candidate then
            lastProtectedParent = candidate
            return gui
        end
    end
    return nil
end

 
function Utility.createStagger(delayTime, callback, delayInitially)
	 
	 
	 
	 
	 
	 
	 
	 
	local staggerActive = false
	local multipleCalls = false
	if not delayTime or delayTime == 0 then
		 
		 
		delayTime = 0.01
	end
	local function staggeredCallback(...)
		if staggerActive then
			multipleCalls = true
			return
		end
		local packedArgs = table.pack(...)
		staggerActive = true
		multipleCalls = false
		__hubSpawn(function()
			if delayInitially then
				task.wait(delayTime)
			end
			callback(table.unpack(packedArgs))
		end)
		__hubDelay(delayTime, function()
			staggerActive = false
			if multipleCalls then
				 
				 
				staggeredCallback(table.unpack(packedArgs))
			end
		end)
	end
	return staggeredCallback
end

function Utility.round(n)
	 
	return math.floor(n + 0.5)
end

function Utility.reverseTable(t)
	for i = 1, math.floor(#t/2) do
		local j = #t - i + 1
		t[i], t[j] = t[j], t[i]
	end
end

function Utility.copyTable(t)
	 
	assert(type(t) == "table", "First argument must be a table")
	local tCopy = table.create(#t)
	for k,v in pairs(t) do
		if (type(v) == "table") then
			tCopy[k] = Utility.copyTable(v)
		else
			tCopy[k] = v
		end
	end
	return tCopy
end

local validCharacters = {"a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z","A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z","1","2","3","4","5","6","7","8","9","0","<",">","?","@","{","}","[","]","!","(",")","=","+","~","#"}
function Utility.generateUID(length)
	length = length or 8
	local UID = ""
	local list = validCharacters
	local total = #list
	for i = 1, length do
		local randomCharacter = list[math.random(1, total)]
		UID = UID..randomCharacter
	end
	return UID
end

local instanceTrackers = {}
function Utility.setVisible(instance, bool, sourceUID)
	 
	 
	 
	 
	local tracker = instanceTrackers[instance]
	if not tracker then
		tracker = {}
		instanceTrackers[instance] = tracker
		instance.Destroying:Once(function()
			instanceTrackers[instance] = nil
		end)
	end
	if not bool then
		tracker[sourceUID] = true
	else
		tracker[sourceUID] = nil
	end
	local isVisible = bool
	if bool then
		for sourceUID, _ in pairs(tracker) do
			isVisible = false
			break
		end
	end
	instance.Visible = isVisible
end

function Utility.formatStateName(incomingStateName)
	return string.upper(string.sub(incomingStateName, 1, 1))..string.lower(string.sub(incomingStateName, 2))
end

function Utility.localPlayerRespawned(callback)
	 
	 
	 
	 
	 
	 
	__hubConnect(localPlayer.CharacterRemoving, callback)
end

function Utility.getClippedContainer(screenGui)
	 
	 
	local clippedContainer = screenGui:FindFirstChild("ClippedContainer")
	if not clippedContainer then
		clippedContainer = Instance.new("Folder")
		clippedContainer.Name = "ClippedContainer"
		clippedContainer.Parent = screenGui
	end
	return clippedContainer
end

local Janitor = __BUNDLED_MODULES["Packages/Janitor"]()
local GuiService = game:GetService("GuiService")
function Utility.clipOutside(icon, instance)
	local cloneJanitor = icon.janitor:add(Janitor.new())
	instance.Destroying:Once(function()
		cloneJanitor:Destroy()
	end)
	icon.janitor:add(instance)

	local originalParent = instance.Parent
	local clone = cloneJanitor:add(Instance.new("Frame"))
	clone:SetAttribute("IsAClippedClone", true)
	clone.Name = instance.Name
	clone.AnchorPoint = instance.AnchorPoint
	clone.Size = instance.Size
	clone.Position = instance.Position
	clone.BackgroundTransparency = 1
	clone.LayoutOrder = instance.LayoutOrder
	clone.Parent = originalParent

	local valueInstance = Instance.new("ObjectValue")
	valueInstance.Name = "OriginalInstance"
	valueInstance.Value = instance
	valueInstance.Parent = clone

	local valueInstanceCopy = valueInstance:Clone()
	instance:SetAttribute("HasAClippedClone", true)
	valueInstanceCopy.Name = "ClippedClone"
	valueInstanceCopy.Value = clone
	valueInstanceCopy.Parent = instance

	local screenGui
	local Icon = icon._iconRef
	local container = Icon.container
	local function updateScreenGui()
		local originalScreenGui = originalParent and originalParent:FindFirstAncestorWhichIsA("ScreenGui")
		if not originalScreenGui then
			return
		end
		if string.match(originalScreenGui.Name, "Clipped") then
			screenGui = originalScreenGui
			return
		end
		 
		 
		screenGui = container[originalScreenGui.Name.."Clipped"] or originalScreenGui
		instance.AnchorPoint = Vector2.new(0, 0)
		instance.Parent = Utility.getClippedContainer(screenGui)
	end
	cloneJanitor:add(__hubConnect(icon.alignmentChanged, updateScreenGui))
	updateScreenGui()

	 
	for _, child in pairs(instance:GetChildren()) do
		if child:IsA("UIAspectRatioConstraint") then
			child:Clone().Parent = clone
		end
	end

	 
	 
	 
	local widget = icon.widget
	local isOutsideParent = false
	local ignoreVisibilityUpdater = instance:GetAttribute("IgnoreVisibilityUpdater")
	local function updateVisibility()
		if ignoreVisibilityUpdater then
			return
		end
		local isVisible = widget.Visible
		if isOutsideParent then
			isVisible = false
		end
		Utility.setVisible(instance, isVisible, "ClipHandler")
	end
	cloneJanitor:add(__hubConnect(widget:GetPropertyChangedSignal("Visible"), updateVisibility))

	local previousScroller
	local function checkIfOutsideParentXBounds()
		 
		__hubDefer(function()
			 
			 
			local parentInstance
			local ourUID = icon.UID
			local nextIconUID = ourUID
			local shouldClipToParent = instance:GetAttribute("ClipToJoinedParent")
			if shouldClipToParent then
				for i = 1, 10 do  
					local nextIcon = Icon.getIconByUID(nextIconUID)
					if not nextIcon then
						break
					end
					local nextParentInstance = nextIcon.joinedFrame
					nextIconUID = nextIcon.parentIconUID
					if not nextParentInstance then
						break
					end
					parentInstance = nextParentInstance
					if parentInstance and parentInstance.Name == "DropdownScroller" then
						break
					end
				end
			end
			if not parentInstance then
				isOutsideParent = false
				updateVisibility()
				return
			end
			local pos = instance.AbsolutePosition
			local halfSize = instance.AbsoluteSize/2
			local parentPos = parentInstance.AbsolutePosition
			local parentSize = parentInstance.AbsoluteSize
			local posHalf = (pos + halfSize)
			local exceededLeft = posHalf.X < parentPos.X
			local exceededRight = posHalf.X > (parentPos.X + parentSize.X)
			local exceededTop = posHalf.Y < parentPos.Y
			local exceededBottom = posHalf.Y > (parentPos.Y + parentSize.Y)
			local hasExceeded = exceededLeft or exceededRight or exceededTop or exceededBottom
			if hasExceeded ~= isOutsideParent then
				isOutsideParent = hasExceeded
				updateVisibility()
			end
			if parentInstance:IsA("ScrollingFrame") and previousScroller ~= parentInstance then
				previousScroller = parentInstance
				local connection = __hubConnect(parentInstance:GetPropertyChangedSignal("AbsoluteWindowSize"), function()
					checkIfOutsideParentXBounds()
				end)
				cloneJanitor:add(connection, "Disconnect", "TrackUtilityScroller-"..ourUID)
			end
		end)
	end

	local camera = workspace.CurrentCamera
	local additionalOffsetX = instance:GetAttribute("AdditionalOffsetX") or 0
	local function trackProperty(property)
		local absoluteProperty = "Absolute"..property
		local function updateProperty()
			local cloneValue = clone[absoluteProperty]
			local absoluteValue = UDim2.fromOffset(cloneValue.X, cloneValue.Y)
			if property == "Position" then

				 
				local SIDE_PADDING = 4
				local limitX = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 1280) - instance.AbsoluteSize.X - SIDE_PADDING
				local inputX = absoluteValue.X.Offset
				if inputX < SIDE_PADDING then
					inputX = SIDE_PADDING
				elseif inputX > limitX then
					inputX = limitX
				end
				absoluteValue = UDim2.fromOffset(inputX, absoluteValue.Y.Offset)

				 
				 
				local topbarInset = GuiService.TopbarInset
				local viewportWidth = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 1280)
				local guiWidth = screenGui.AbsoluteSize.X
				local guiOffset = screenGui.AbsolutePosition.X
				 
				local oldTopbarCenterOffset = 0 
				local offsetX = if Icon.isOldTopbar then guiOffset else viewportWidth - guiWidth - oldTopbarCenterOffset
				
				 
				offsetX -= additionalOffsetX
				absoluteValue += UDim2.fromOffset(-offsetX, topbarInset.Height)

				 
				checkIfOutsideParentXBounds()

			end
			instance[property] = absoluteValue
		end
		
		 
		local updatePropertyStaggered = Utility.createStagger(0.01, updateProperty)
		cloneJanitor:add(__hubConnect(clone:GetPropertyChangedSignal(absoluteProperty), updatePropertyStaggered))
		cloneJanitor:add(__hubConnect(clone:GetAttributeChangedSignal("ForceUpdate"), function()
			updatePropertyStaggered()
		end))

		 
		 
		 
		 
		 
		 
		 
		 
		local updatePropertyPatch = Utility.createStagger(0.5, updateProperty, true)
		cloneJanitor:add(__hubConnect(clone:GetPropertyChangedSignal(absoluteProperty), updatePropertyPatch))
		
		 
		 
		 
		if property == "Position" then
			cloneJanitor:add(__hubConnect(screenGui:GetPropertyChangedSignal("AbsoluteSize"), function()
				updatePropertyStaggered()
			end))
		end

	end
	__hubDelay(0.1, checkIfOutsideParentXBounds)
	checkIfOutsideParentXBounds()
	updateVisibility()
	trackProperty("Position")
	
	 
	cloneJanitor:add(__hubConnect(instance:GetPropertyChangedSignal("Visible"), function()
		 
		 
	end))

	 
	local shouldTrackCloneSize = instance:GetAttribute("TrackCloneSize")
	if shouldTrackCloneSize then
		trackProperty("Size")
	else
		cloneJanitor:add(__hubConnect(instance:GetPropertyChangedSignal("AbsoluteSize"), function()
			local absolute = instance.AbsoluteSize
			clone.Size = UDim2.fromOffset(absolute.X, absolute.Y)
		end))
	end

	return clone
end

function Utility.joinFeature(originalIcon, parentIcon, iconsArray, scrollingFrameOrFrame)

	 
	local joinJanitor = originalIcon.joinJanitor
	joinJanitor:Cleanup()
	if not scrollingFrameOrFrame then
		originalIcon:leave()
		return
	end
	originalIcon.parentIconUID = parentIcon.UID
	originalIcon.joinedFrame = scrollingFrameOrFrame
	local function updateAlignent()
		local parentAlignment = parentIcon.alignment
		if parentAlignment == "Center" then
			parentAlignment = "Left"
		end
		originalIcon:setAlignment(parentAlignment, true)
	end
	joinJanitor:add(__hubConnect(parentIcon.alignmentChanged, updateAlignent))
	updateAlignent()
	originalIcon:modifyTheme({"IconButton", "BackgroundTransparency", 1}, "JoinModification")
	originalIcon:modifyTheme({"ClickRegion", "Active", false}, "JoinModification")
	if parentIcon.childModifications then
		 
		 
		 
		__hubDefer(function()
			originalIcon:modifyTheme(parentIcon.childModifications, parentIcon.childModificationsUID)
		end)
	end
	 
	local clickRegion = originalIcon:getInstance("ClickRegion")
	local function makeSelectable()
		clickRegion.Selectable = parentIcon.isSelected
	end
	joinJanitor:add(__hubConnect(parentIcon.toggled, makeSelectable))
	__hubDefer(makeSelectable)
	joinJanitor:add(function()
		clickRegion.Selectable = true
	end)
	 

	 
	 
	local originalIconUID = originalIcon.UID
	table.insert(iconsArray, originalIconUID)
	parentIcon:autoDeselect(false)
	parentIcon.childIconsDict[originalIconUID] = true
	if not parentIcon.isEnabled then
		parentIcon:setEnabled(true)
	end
	originalIcon.joinedParent:Fire(parentIcon)

	 
	 
	joinJanitor:add(function()
		local joinedFrame = originalIcon.joinedFrame
		if not joinedFrame then
			return
		end
		for i, iconUID in pairs(iconsArray) do
			if iconUID == originalIconUID then
				table.remove(iconsArray, i)
				break
			end
		end
		local Icon = originalIcon._iconRef
		local parentIcon = Icon.getIconByUID(originalIcon.parentIconUID)
		if not parentIcon then
			return
		end
		originalIcon:setAlignment(originalIcon.originalAlignment)
		originalIcon.parentIconUID = false
		originalIcon.joinedFrame = false
		 
		originalIcon:removeModification("JoinModification")
		
		local parentHasNoChildren = true
		local parentChildIcons = parentIcon.childIconsDict
		parentChildIcons[originalIconUID] = nil
		for childIconUID, _ in pairs(parentChildIcons) do
			parentHasNoChildren = false
			break
		end
		if parentHasNoChildren and not parentIcon.isAnOverflow then
			parentIcon:setEnabled(false)
		end
		updateAlignent()

	end)

end



return Utility
end

__BUNDLED_MODULES["Features/Themes/Default"] = function()
 
 
 
 
 
 
 
 
 
 
 
 
 
 


return {
	
	 
	{"IconCorners", "CornerRadius", UDim.new(1, 0)},
	{"Selection", "RotationSpeed", 1},
	{"Selection", "Size", UDim2.new(1, 0, 1, 1)},
	{"Selection", "Position", UDim2.new(0, 0, 0, 0)},
	{"SelectionGradient", "Color", ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(86, 86, 86)),
	})},
	
	 
	{"IconImage", "Image", "", "Deselected"},
	{"IconLabel", "Text", "", "Deselected"},
	{"IconLabel", "Position", UDim2.fromOffset(0, 0), "Deselected"},  
	{"Widget", "DesiredWidth", 44, "Deselected"},
	{"Widget", "MinimumWidth", 44, "Deselected"},
	{"Widget", "MinimumHeight", 44, "Deselected"},
	{"Widget", "BorderSize", 4, "Deselected"},
  	{"IconButton", "BackgroundColor3", Color3.fromRGB(18, 18, 21), "Deselected"},
	{"IconButton", "BackgroundTransparency", 0.08, "Deselected"},
	{"IconImageScale", "Value", 0.5, "Deselected"},
	{"IconImageCorner", "CornerRadius", UDim.new(0, 0), "Deselected"},
	{"IconImage", "ImageColor3", Color3.fromRGB(255, 255, 255), "Deselected"},
	{"IconImage", "ImageTransparency", 0, "Deselected"},
	{"IconImageRatio", "AspectRatio", 1, "Deselected"},
	{"IconLabel", "FontFace", Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal), "Deselected"},
	{"IconLabel", "TextSize", 16, "Deselected"},
	{"IconSpot", "BackgroundTransparency", 1, "Deselected"},
	{"IconOverlay", "BackgroundTransparency", 0.85, "Deselected"},
	{"IconSpotGradient", "Enabled", false, "Deselected"},
	{"IconGradient", "Enabled", false, "Deselected"},
	{"ClickRegion", "Active", true, "Deselected"},   
	{"Menu", "Active", false, "Deselected"},
	{"ContentsList", "HorizontalAlignment", Enum.HorizontalAlignment.Center, "Deselected"},
  	{"Dropdown", "BackgroundColor3", Color3.fromRGB(18, 18, 21), "Deselected"},
	{"Dropdown", "BackgroundTransparency", 0.08, "Deselected"},
	{"Dropdown", "MaxIcons", 4.5, "Deselected"},
	{"Menu", "MaxIcons", 4, "Deselected"},
	{"Notice", "Position", UDim2.new(1, -12, 0, -1), "Deselected"},
	{"Notice", "Size", UDim2.new(0, 20, 0, 20), "Deselected"},
	{"NoticeLabel", "TextSize", 13, "Deselected"},
	{"PaddingLeft", "Size", UDim2.new(0, 9, 1, 0), "Deselected"},
	{"PaddingRight", "Size", UDim2.new(0, 11, 1, 0), "Deselected"},
	
	 
	 
	{"IconSpot", "BackgroundTransparency", 0.7, "Selected"},
	{"IconSpot", "BackgroundColor3", Color3.fromRGB(255, 255, 255), "Selected"},
	{"IconSpotGradient", "Enabled", true, "Selected"},
	{"IconSpotGradient", "Rotation", 45, "Selected"},
	{"IconSpotGradient", "Color", ColorSequence.new(Color3.fromRGB(96, 98, 100), Color3.fromRGB(77, 78, 80)), "Selected"},
	
	
	 
	 
	
}
end

__BUNDLED_MODULES["Features/Themes"] = function()
 
 
 
 



 
local Themes = {}
local Utility = __BUNDLED_MODULES["Utility"]()
local baseTheme = __BUNDLED_MODULES["Features/Themes/Default"]()



 
function Themes.getThemeValue(stateGroup, instanceName, property, iconState)
	if stateGroup then
		for _, detail in pairs(stateGroup) do
			local checkingInstanceName, checkingPropertyName, checkingValue = unpack(detail)
			if instanceName == checkingInstanceName and property == checkingPropertyName then
				return checkingValue
			end
		end
	end
	return nil
end

function Themes.getInstanceValue(instance, property)
	local success, value = pcall(function()
		return instance[property]
	end)
	if not success then
		value = instance:GetAttribute(property)
	end
	return value
end

function Themes.getRealInstance(instance)
	if not instance:GetAttribute("IsAClippedClone") then
		return
	end
	local originalInstance = instance:FindFirstChild("OriginalInstance")
	if not originalInstance then
		return
	end
	return originalInstance.Value
end

function Themes.getClippedClone(instance)
	if not instance:GetAttribute("HasAClippedClone") then
		return
	end
	local clippedClone = instance:FindFirstChild("ClippedClone")
	if not clippedClone then
		return
	end
	return clippedClone.Value
end

function Themes.refresh(icon, instance, specificProperty)
	 
	 
	if specificProperty then
		local stateGroup = icon:getStateGroup()
		local value = Themes.getThemeValue(stateGroup, instance.Name, specificProperty) or Themes.getInstanceValue(instance, specificProperty)
		Themes.apply(icon, instance, specificProperty, value, true)
		return
	end
	 
	 
	local stateGroup = icon:getStateGroup()
	if not stateGroup then
		return
	end
	local validInstances = {[instance.Name] = instance}
	for _, child in pairs(instance:GetDescendants()) do
		local collective = child:GetAttribute("Collective")
		if collective then
			validInstances[collective] = child
		end
		validInstances[child.Name] = child
	end
	for _, detail in pairs(stateGroup) do
		local checkingInstanceName, checkingPropertyName, checkingValue = unpack(detail)
		local instanceToUpdate = validInstances[checkingInstanceName]
		if instanceToUpdate then
			Themes.apply(icon, instanceToUpdate.Name, checkingPropertyName, checkingValue, true)
		end
	end
	return
end

function Themes.apply(icon, collectiveOrInstanceNameOrInstance, property, value, forceApply)
	 
	 
	 
	 
	if icon.isDestroyed then
		return
	end
	local instances
	local collectiveOrInstanceName = collectiveOrInstanceNameOrInstance
	if typeof(collectiveOrInstanceNameOrInstance) == "Instance" then
		instances = {collectiveOrInstanceNameOrInstance}
		collectiveOrInstanceName = collectiveOrInstanceNameOrInstance.Name
	else
		instances = icon:getInstanceOrCollective(collectiveOrInstanceNameOrInstance)
	end
	local key = collectiveOrInstanceName.."-"..property
	local customBehaviour = icon.customBehaviours[key]
	for _, instance in pairs(instances) do
		local clippedClone = Themes.getClippedClone(instance)
		if clippedClone then
			 
			 
			 
			 
			table.insert(instances, clippedClone)
		end
	end
	for _, instance in pairs(instances) do
		if property == "Position" and Themes.getClippedClone(instance) then
			 
			continue
		elseif property == "Size" and Themes.getRealInstance(instance) then
			 
			continue
		end
		local currentValue = Themes.getInstanceValue(instance, property)
		if not forceApply and value == currentValue then
			continue
		end
		if customBehaviour then
			local newValue = customBehaviour(value, instance, property)
			if newValue ~= nil then
				value = newValue
			end
		end
		local success = pcall(function()
			instance[property] = value
		end)
		if not success then
			 
			 
			 
			 
			 
			instance:SetAttribute(property, value)
		end
	end
end

function Themes.getModifications(modifications)
	if typeof(modifications[1]) ~= "table" then
		 
		 
		modifications = {modifications}
	end
	return modifications
end

function Themes.merge(detail, modification, callback)
	local instanceName, property, value, stateName = table.unpack(modification)
	local checkingInstanceName, checkingPropertyName, _, checkingStateName = table.unpack(detail)
	if instanceName == checkingInstanceName and property == checkingPropertyName and Themes.statesMatch(stateName, checkingStateName) then
		detail[3] = value
		if callback then
			callback(detail)
		end
		return true
	end
	return false
end

function Themes.modify(icon, modifications, modificationsUID)
	 
	 
	 
	 
	 
	 
	 
	__hubSpawn(function()
		modificationsUID = modificationsUID or Utility.generateUID()
		modifications = Themes.getModifications(modifications)
		for _, modification in pairs(modifications) do
			local instanceName, property, value, iconState = table.unpack(modification)
			if iconState == nil then
				 
				Themes.modify(icon, {instanceName, property, value, "Selected"}, modificationsUID)
				Themes.modify(icon, {instanceName, property, value, "Viewing"}, modificationsUID)
			end
			local chosenState = Utility.formatStateName(iconState or "Deselected")
			local stateGroup = icon:getStateGroup(chosenState)
			local function nowSetIt()
				if chosenState == icon.activeState then
					Themes.apply(icon, instanceName, property, value)
				end
			end
			local function updateRecord()
				for stateName, detail in pairs(stateGroup) do
					local didMerge = Themes.merge(detail, modification, function(detail)
						detail[5] = modificationsUID
						nowSetIt()
					end)
					if didMerge then
						return
					end
				end
				local detail = {instanceName, property, value, chosenState, modificationsUID}
				table.insert(stateGroup, detail)
				nowSetIt()
			end
			updateRecord()
		end
	end)
	return modificationsUID
end

function Themes.remove(icon, modificationsUID)
	for iconState, stateGroup in pairs(icon.appearance) do
		for i = #stateGroup, 1, -1 do
			local detail = stateGroup[i]
			local checkingUID = detail[5]
			if checkingUID == modificationsUID then
				table.remove(stateGroup, i)
			end
		end
	end
	Themes.rebuild(icon)
end

function Themes.removeWith(icon, instanceName, property, state)
	for iconState, stateGroup in pairs(icon.appearance) do
		if state == iconState or not state then
			for i = #stateGroup, 1, -1 do
				local detail = stateGroup[i]
				local detailName = detail[1]
				local detailProperty = detail[2]
				if detailName == instanceName and detailProperty == property then
					table.remove(stateGroup, i)
				end
			end
		end
	end
	Themes.rebuild(icon)
end

function Themes.change(icon)
	 
	 
	local stateGroup = icon:getStateGroup()
	for _, detail in pairs(stateGroup) do
		local instanceName, property, value = unpack(detail)
		Themes.apply(icon, instanceName, property, value)
	end
end

function Themes.set(icon, theme)
	 
	 
	 
	local themesJanitor = icon.themesJanitor
	themesJanitor:Cleanup()
	themesJanitor:add(__hubConnect(icon.stateChanged, function()
		Themes.change(icon)
	end))
	icon.appliedTheme = theme
	Themes.rebuild(icon)
end

function Themes.statesMatch(state1, state2)
	 
	local state1lower = (state1 and string.lower(state1))
	local state2lower = (state2 and string.lower(state2))
	return state1lower == state2lower or not state1 or not state2
end

function Themes.rebuild(icon)
	 
	 
	 
	 
	local appliedTheme = icon.appliedTheme
	local statesArray = {"Deselected", "Selected", "Viewing"}
	local function generateTheme()
		for _, stateName in pairs(statesArray) do
			 
			 
			 
			local stateAppearance = {}
			local function updateDetails(theme, incomingStateName)
				 
				if not theme then
					return
				end
				for _, detail in pairs(theme) do
					local modificationsUID = detail[5]
					local detailStateName = detail[4]
					if Themes.statesMatch(incomingStateName, detailStateName) then
						local key = detail[1].."-"..detail[2]
						local newDetail = Utility.copyTable(detail)
						newDetail[5] = modificationsUID
						stateAppearance[key] = newDetail
					end
				end
			end
			 
			if stateName == "Selected" then
				updateDetails(baseTheme, "Deselected")
			end
			updateDetails(baseTheme, "Empty")
			updateDetails(baseTheme, stateName)
			 
			if appliedTheme ~= baseTheme then
				if stateName == "Selected" then
					updateDetails(appliedTheme, "Deselected")
				end
				updateDetails(baseTheme, "Empty")
				updateDetails(appliedTheme, stateName)
			end
			 
			 
			local alreadyAppliedTheme = {}
			local alreadyAppliedGroup = icon.appearance[stateName]
			if alreadyAppliedGroup then
				for _, modifier in pairs(alreadyAppliedGroup) do
					local modificationsUID = modifier[5]
					if modificationsUID ~= nil then
						local modification = {modifier[1], modifier[2], modifier[3], stateName, modificationsUID}
						table.insert(alreadyAppliedTheme, modification)
					end
				end
			end
			updateDetails(alreadyAppliedTheme, stateName)
			 
			local finalStateAppearance = {}
			for _, detail in pairs(stateAppearance) do
				table.insert(finalStateAppearance, detail)
			end
			icon.appearance[stateName] = finalStateAppearance
		end
		Themes.change(icon)
	end
	generateTheme()
end



return Themes
end

__BUNDLED_MODULES["Elements/Selection"] = function()
return function(Icon)

	 
	 
	local selectionContainer = Instance.new("Frame")
	selectionContainer.Name = "SelectionContainer"
	selectionContainer.Visible = false
	
	local selection = Instance.new("Frame")
	selection.Name = "Selection"
	selection.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	selection.BackgroundTransparency = 1
	selection.BorderColor3 = Color3.fromRGB(0, 0, 0)
	selection.BorderSizePixel = 0
	selection.Parent = selectionContainer

	local UIStroke = Instance.new("UIStroke")
	UIStroke.Name = "UIStroke"
	UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	UIStroke.Color = Color3.fromRGB(255, 255, 255)
	UIStroke.Thickness = 3
	UIStroke.Parent = selection

	local selectionGradient = Instance.new("UIGradient")
	selectionGradient.Name = "SelectionGradient"
	selectionGradient.Parent = UIStroke

	local UICorner = Instance.new("UICorner")
	UICorner:SetAttribute("Collective", "IconCorners")
	UICorner.Name = "UICorner"
	UICorner.CornerRadius = UDim.new(1, 0)
	UICorner.Parent = selection
	
	local RunService = game:GetService("RunService")
	local GuiService = game:GetService("GuiService")
	local rotationSpeed = 1
	__hubConnect(selection:GetAttributeChangedSignal("RotationSpeed"), function()
		rotationSpeed = selection:GetAttribute("RotationSpeed")
	end)
	__hubConnect(RunService.Heartbeat, function()
		if not GuiService.SelectedObject then
			return
		end
		selectionGradient.Rotation = (os.clock() * rotationSpeed * 100) % 360
	end)

	return selectionContainer
	
end
end

__BUNDLED_MODULES["Features/Gamepad"] = function()
 
 
 
 
 



 
local GamepadService = game:GetService("GamepadService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")



 
local DEFAULT_HIGHLIGHT_KEY = Enum.KeyCode.DPadUp  
local GAMEPAD_INPUT = Enum.PreferredInput.Gamepad
local Gamepad = {}
local Icon



 
 
function Gamepad.start(incomingIcon)
	
	 
	Icon = incomingIcon
	Icon.highlightKey = if Icon.highlightKey ~= nil then Icon.highlightKey else DEFAULT_HIGHLIGHT_KEY  
	Icon.highlightIcon = false  
	
	 
	 
	__hubDelay(1, function()
		 
		local iconsDict = Icon.iconsDictionary
		local function getIconFromSelectedObject()
			local clickRegion = GuiService.SelectedObject
			local iconUID = clickRegion and clickRegion:GetAttribute("CorrespondingIconUID")
			local icon = iconUID and iconsDict[iconUID]
			return icon
		end
		
		 
		local previousHighlightedIcon
		local usedIndicatorOnce = DEFAULT_HIGHLIGHT_KEY ~= Icon.highlightKey
		local usedBOnce = DEFAULT_HIGHLIGHT_KEY ~= Icon.highlightKey
		local Selection = __BUNDLED_MODULES["Elements/Selection"]()
		local function updateSelectedObject()
			local icon = getIconFromSelectedObject()
			local isUsingGamepad = UserInputService.PreferredInput == GAMEPAD_INPUT
			if icon then
				if isUsingGamepad then
					local clickRegion = icon:getInstance("ClickRegion")
					local selection = icon.selection
					if not selection then
						selection = icon.janitor:add(Selection(Icon))
						selection:SetAttribute("IgnoreVisibilityUpdater", true)
						selection.Parent = icon.widget
						icon.selection = selection
						icon:refreshAppearance(selection)  
					end
					clickRegion.SelectionImageObject = selection.Selection
				end
				if previousHighlightedIcon and previousHighlightedIcon ~= icon then
					previousHighlightedIcon:setIndicator()
				end
				local newIndicator = if isUsingGamepad and not usedBOnce and not icon.parentIconUID then Enum.KeyCode.ButtonB else nil
				previousHighlightedIcon = icon
				Icon.lastHighlightedIcon = icon
				icon:setIndicator(newIndicator)
			else
				local newIndicator = if isUsingGamepad and not usedIndicatorOnce then Icon.highlightKey else nil
				if not previousHighlightedIcon then
					previousHighlightedIcon = Gamepad.getIconToHighlight()
				end
				if newIndicator == Icon.highlightKey then
					 
					 
					usedIndicatorOnce = true
				else
					 
				end
				if previousHighlightedIcon then
					previousHighlightedIcon:setIndicator(newIndicator)
				end
			end
		end
		__hubConnect(GuiService:GetPropertyChangedSignal("SelectedObject"), updateSelectedObject)

		 
		local function preferredInputChanged()
			local preferredInput = UserInputService.PreferredInput
			local isUsingGamepad = preferredInput == GAMEPAD_INPUT

			if not isUsingGamepad then
				usedIndicatorOnce = false
				usedBOnce = false
			end
			updateSelectedObject()
		end
		__hubConnect(UserInputService:GetPropertyChangedSignal("PreferredInput"), preferredInputChanged)
		preferredInputChanged()

		 
		 
		 
		__hubConnect(UserInputService.InputBegan, function(input, touchingAnObject)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				 
				 
				 
				local icon = getIconFromSelectedObject()
				if icon then
					GuiService.SelectedObject = nil
				end
				return
			end
			if input.KeyCode ~= Icon.highlightKey then
				return
			end
			local iconToHighlight = Gamepad.getIconToHighlight()
			if iconToHighlight then
				if GamepadService.GamepadCursorEnabled then
					task.wait(0.2)
					GamepadService:DisableGamepadCursor()
				end
				local clickRegion = iconToHighlight:getInstance("ClickRegion")
				GuiService.SelectedObject = clickRegion
			end
		end)
	end)
end

function Gamepad.getIconToHighlight()
	 
	 
	local iconsDict = Icon.iconsDictionary
	local iconToHighlight = Icon.highlightIcon or Icon.lastHighlightedIcon
	if not iconToHighlight then
		local currentX
		for _, icon in pairs(iconsDict) do
			if icon.parentIconUID then
				continue
			end
			local thisX = icon.widget.AbsolutePosition.X
			if not currentX or thisX < currentX then
				iconToHighlight = icon
				currentX = iconToHighlight.widget.AbsolutePosition.X
			end
		end
	end
	return iconToHighlight
end

 
function Gamepad.registerButton(buttonInstance)
	 
	 
	 
	 
	local inputBegan = false
	__hubConnect(buttonInstance.InputBegan, function(input)
		 
		 
		 
		inputBegan = true
		task.wait()
		task.wait()
		inputBegan = false
	end)
	local connection = __hubConnect(UserInputService.InputBegan, function(input)
		task.wait()
		if input.KeyCode == Enum.KeyCode.ButtonA and inputBegan then
			 
			task.wait(0.2)
			GamepadService:DisableGamepadCursor()
			GuiService.SelectedObject = buttonInstance
			return
		end
		local isSelected = GuiService.SelectedObject == buttonInstance
		local unselectKeyCodes = {"ButtonB", "ButtonSelect"}
		local keyName = input.KeyCode.Name
		if table.find(unselectKeyCodes, keyName) and isSelected then
			 
			 
			 
			if not(keyName == "ButtonSelect" and not GamepadService.GamepadCursorEnabled) then
				GuiService.SelectedObject = nil
			end
		end
	end)
	buttonInstance.Destroying:Once(function()
		connection:Disconnect()
	end)
end



return Gamepad

end

__BUNDLED_MODULES["Features/Overflow"] = function()
 
local Utility = __BUNDLED_MODULES["Utility"]()

 
local Players = Utility.Clone(game:GetService("Players"))

 
local Overflow = {}
local holders = {}
local orderedAvailableIcons = {}
local iconsDict
local currentCamera = workspace.CurrentCamera
local overflowIcons = {}
local overflowIconUIDs = {}
local Icon


 
local function getRootGuis()
    local roots = {}
    local seen = {}
    local function add(root)
        if typeof(root) == "Instance" and not seen[root] then
            seen[root] = true
            table.insert(roots, root)
        end
    end
    if type(gethui) == "function" then
        local ok, hiddenUi = pcall(gethui)
        if ok then add(hiddenUi) end
    end
    local coreOk, coreGui = pcall(game.GetService, game, "CoreGui")
    if coreOk then add(coreGui) end
    local player = Players.LocalPlayer
    if player then add(player:FindFirstChildOfClass("PlayerGui")) end
    return roots
end

local function findTopbarAssets(excluded)
    local bestHolders, bestGui, bestCount
    for _, root in ipairs(getRootGuis()) do
        local childrenOk, children = pcall(function()
            return root:GetChildren()
        end)
        for _, screenGui in ipairs(childrenOk and children or {}) do
            if screenGui:IsA("ScreenGui") and screenGui.Enabled
                and not (excluded and excluded[screenGui])
                and screenGui.ScreenInsets == Enum.ScreenInsets.TopbarSafeInsets then
                local owned = false
                for _, ownGui in pairs(Icon.container) do
                    if screenGui == ownGui then
                        owned = true
                        break
                    end
                end
                if not owned then
                    local folder = screenGui:FindFirstChild("Holders")
                    local left = folder and folder:FindFirstChild("Left")
                    if left and left:IsA("GuiObject") and left:GetAttribute("IsAHolder") then
                        local candidate = {}
                        for _, holder in ipairs(folder:GetChildren()) do
                            if holder:IsA("GuiObject") and holder:GetAttribute("IsAHolder") then
                                candidate[holder.Name] = holder
                            end
                        end
                        local count = 0
                        for _, child in ipairs(left:GetChildren()) do
                            if child:IsA("GuiObject") and child.Visible then
                                count += 1
                            end
                        end
                        if not bestCount or count > bestCount then
                            bestHolders, bestGui, bestCount = candidate, screenGui, count
                        end
                    end
                end
            end
        end
    end
    return bestHolders or {}, bestGui
end

 
function Overflow.start(incomingIcon)
    Icon = incomingIcon
    iconsDict = Icon.iconsDictionary

    local currentHost
    local invalidHosts = setmetatable({}, { __mode = "k" })
    local observedHosts = setmetatable({}, { __mode = "k" })
    local observedLeftHolders = setmetatable({}, { __mode = "k" })
    local pollOnce
    local requestPoll

    local function realignOwnIcons()
        for _, icon in pairs(iconsDict) do
            if icon and not icon.isDestroyed then
                pcall(function()
                    icon:align(icon.alignment ~= "" and icon.alignment or "Left", true)
                end)
            end
        end
    end

    local function releaseHost(host)
        if currentHost ~= host then
            return
        end
        currentHost = nil
        Icon.topbarHoldersOverride = nil
        Icon.topbarPrimaryScreenGuiOverride = nil
        realignOwnIcons()
        requestPoll()
    end

    local function observeHost(host)
        if observedHosts[host] then
            return
        end
        observedHosts[host] = true
        __hubConnect(host.Destroying, function()
            invalidHosts[host] = true
            releaseHost(host)
        end)
        __hubConnect(host.AncestryChanged, function(_, parent)
            if parent == nil then
                releaseHost(host)
            end
        end)
        __hubConnect(host:GetPropertyChangedSignal("Enabled"), function()
            if host.Enabled then
                requestPoll()
            else
                releaseHost(host)
            end
        end)
    end

    pollOnce = function()
        local holders, host = findTopbarAssets(invalidHosts)
        if not host or not holders.Left then
            if currentHost then
                releaseHost(currentHost)
            end
            return
        end
        if currentHost == host and Icon.topbarHoldersOverride
            and Icon.topbarHoldersOverride.Left == holders.Left then
            return
        end
        currentHost = host
        Icon.topbarHoldersOverride = holders
        Icon.topbarPrimaryScreenGuiOverride = host
        observeHost(host)
        realignOwnIcons()
    end

    local pollQueued = false
    requestPoll = function()
        if pollQueued then
            return
        end
        pollQueued = true
        __hubDefer(function()
            pollQueued = false
            pollOnce()
        end)
    end

    local burstRunning = false
    local function startPollBurst()
        if burstRunning then
            return
        end
        burstRunning = true
        __hubSpawn(function()
            for _ = 1, 10 do
                if not __hubRuntime.alive then
                    break
                end
                pollOnce()
                task.wait(0.2)
            end
            burstRunning = false
        end)
    end

    local function watchLeftHolder(left)
        if observedLeftHolders[left] then
            return
        end
        observedLeftHolders[left] = true
        __hubConnect(left:GetAttributeChangedSignal("IsAHolder"), requestPoll)
    end

    local function watchContainer(container)
        for _, child in ipairs(container:GetChildren()) do
            if child:IsA("ScreenGui") then
                local folder = child:FindFirstChild("Holders")
                local left = folder and folder:FindFirstChild("Left")
                if left and left:IsA("GuiObject") then
                    watchLeftHolder(left)
                end
            end
        end
        __hubConnect(container.DescendantAdded, function(descendant)
            if descendant.Name == "Left" and descendant:IsA("GuiObject") then
                watchLeftHolder(descendant)
            end
            if descendant:IsA("ScreenGui") or descendant.Name == "Holders"
                or descendant.Name == "Left" then
                requestPoll()
                startPollBurst()
            end
        end)
    end

    for _, root in ipairs(getRootGuis()) do
        watchContainer(root)
    end
    local player = Players.LocalPlayer
    if player then
        __hubConnect(player.ChildAdded, function(child)
            if child:IsA("PlayerGui") then
                watchContainer(child)
                startPollBurst()
            end
        end)
    end
    pollOnce()
    startPollBurst()
end

return Overflow

end

__BUNDLED_MODULES["Types"] = function()
 

 

 

type Connection<Variant... = ...any> = {
	Disconnect: (self: Connection<Variant...>) -> (),
}

 

type Signal<Variant... = ...any> = {
	Connect: (self: Signal<Variant...>, func: (Variant...) -> ()) -> Connection<Variant...>,
    Once: (self: Signal<Variant...>, func: (Variant...) -> ()) -> Connection<Variant...>,
	Wait: (self: Signal<Variant...>) -> Variant...,
}

 

export type IconState = "Deselected" | "Selected" | "Viewing"
export type Events = "selected" | "deselected" | "toggled" | "viewingStarted" | "viewingEnded" | "notified"
export type Alignment = "Left" | "Center" | "Right"
export type EventSource = "User" | "OneClick" | "AutoDeselect" | "HideParentFeature" | "Overflow"
export type Modification = { any }


type StaticFunctions = {
	getIcons: typeof(
		 


		function(): { Icon }
			return (nil :: any) :: { Icon }
		end
	),
	getIcon: typeof(
		 


		function(nameOrUID: string): Icon?
			return nil :: any
		end
	),
	removeAll: typeof(
		 


		function()
		end
	),
	setTopbarEnabled: typeof(
		 



		function(enabled: boolean)

		end
	),
	modifyBaseTheme: typeof(
		 


		function(modifications: { Modification })

		end
	),
	setDisplayOrder: typeof(
		 


		function(order: number)

		end
	),
}

type Methods = {
	
	 
	setName: typeof(
		 


		function(self: Icon, name: string): Icon
			return nil :: any
		end
	),
	getInstance: typeof(
		 


		function(self: Icon, instanceName: string): Instance?
			return (nil :: any) :: Instance?
		end
	),
	modifyTheme: typeof(
		 


		function(self: Icon, modifications: {Modification} | Modification): Icon
			return nil :: any
		end
	),
	modifyChildTheme: typeof(
		 


		function(self: Icon, modifications: { Modification }): Icon
			return nil :: any
		end
	),
	setEnabled: typeof(
		 


		function(self: Icon, enabled: boolean): Icon
			return nil :: any
		end
	),
	select: typeof(
		 


		function(self: Icon): Icon
			return nil :: any
		end
	),
	deselect: typeof(
		 


		function(self: Icon): Icon
			return nil :: any
		end
	),
	notify: typeof(
		 



		function(self: Icon, clearNoticeEvent: Signal?): Icon
			return nil :: any
		end
	),
	clearNotices: typeof(
		 


		function(self: Icon): Icon
			return nil :: any
		end
	),
	disableOverlay: typeof(
		 


		function(self: Icon, disabled: boolean): Icon
			return nil :: any
		end
	),
	setImage: typeof(
		 


		function(self: Icon, imageId: string | number, iconState: IconState?): Icon
			return nil :: any
		end
	),
	setLabel: typeof(
		 


		function(self: Icon, text: string, iconState: IconState?): Icon
			return nil :: any
		end
	),
	setOrder: typeof(
		 


		function(self: Icon, order: number, iconState: IconState?): Icon
			return nil :: any
		end
	),
	setCornerRadius: typeof(
		 


		function(self: Icon, udim: UDim2, iconState: IconState?): Icon
			return nil :: any
		end
	),
	align: typeof(
		 


		function(self: Icon, alignment: Alignment?): Icon
			return nil :: any
		end
	),
	setWidth: typeof(
		 


		function(self: Icon, minimumSize: number, iconState: IconState?): Icon
			return nil :: any
		end
	),
	setImageScale: typeof(
		 


		function(self: Icon, scale: number, iconState: IconState?): Icon
			return nil :: any
		end
	),
	setImageRatio: typeof(
		 


		function(self: Icon, ratio: number, iconState: IconState?): Icon
			return nil :: any
		end
	),
	setTextSize: typeof(
		 


		function(self: Icon, textSize: number, iconState: IconState?): Icon
			return nil :: any
		end
	),
	setTextColor: typeof(
		 


		function(self: Icon, color: Color3, iconState: IconState?): Icon
			return nil :: any
		end
	),
	setTextFont: typeof(
		 






		function(self: Icon, font: string | Enum.Font, fontWeight: Enum.FontWeight?, fontStyle: Enum.FontSize?, iconState: IconState?): Icon
			return nil :: any
		end
	),
	bindToggleItem: typeof(
		 


		function(self: Icon, guiObjectOrLayerCollector: GuiObject | LayerCollector): Icon
			return nil :: any
		end
	),
	unbindToggleItem: typeof(
		 


		function(self: Icon, guiObjectOrLayerCollector: GuiObject | LayerCollector): Icon
			return nil :: any
		end
	),
	bindEvent: typeof(
		 




		function(self: Icon, event: Events, callback: (...any) -> ()): Icon
			return nil :: any
		end
	),
	unbindEvent: typeof(
		 


		function(self: Icon, event: Events): Icon
			return nil :: any
		end
	),
	bindToggleKey: typeof(
		 


		function(self: Icon, keycode: Enum.KeyCode): Icon
			return nil :: any
		end
	),
	unbindToggleKey: typeof(
		 


		function(self: Icon, keycode: Enum.KeyCode): Icon
			return nil :: any
		end
	),
	call: typeof(
		 




		function(self: Icon, func: (self: Icon) -> (...any), ...: any): Icon
			return nil :: any
		end
	),
	addToJanitor: typeof(
		 



		function(self: Icon, userdata: unknown): Icon
			return nil :: any
		end
	),
	lock: typeof(
		 


		function(self: Icon): Icon
			return nil :: any
		end
	),
	unlock: typeof(
		 


		function(self: Icon): Icon
			return nil :: any
		end
	),
	debounce: typeof(
		 



		function(self: Icon, seconds: number): Icon
			return nil :: any
		end
	),
	autoDeselect: typeof(
		 



		function(self: Icon, enabled: boolean?): Icon
			return nil :: any
		end
	),
	oneClick: typeof(
		 



		function(self: Icon, enabled: boolean?): Icon
			return nil :: any
		end
	),
	setCaption: typeof(
		 


		function(self: Icon, text: string?): Icon
			return nil :: any
		end
	),
	setCaptionHint: typeof(
		 


		function(self: Icon, keyCode: Enum.KeyCode): Icon
			return nil :: any
		end
	),
	setDropdown: typeof(
		 



		function(self: Icon, icons: { Icon }): Icon
			return nil :: any
		end
	),
	joinDropdown: typeof(
		 



		function(self: Icon, parent: Icon): Icon
			return nil :: any
		end
	),
	setMenu: typeof(
		 



		function(self: Icon, icons: { Icon }): Icon
			return nil :: any
		end
	),
	setFixedMenu: typeof(
		 



		function(self: Icon, icons: { Icon }): Icon
			return nil :: any
		end
	),
	joinMenu: typeof(
		 



		function(self: Icon, parentIcon: Icon): Icon
			return nil :: any
		end
	),
	leave: typeof(
		 


		function(self: Icon): Icon
			return nil :: any
		end
	),
	convertLabelToNumberSpinner: typeof(
		 


		function(self: Icon, numberSpinner: any, func: (...any) -> (...any), ...: any): Icon
			return nil :: any
		end
	),
	destroy: typeof(
		 


		function(self: Icon): Icon
			return nil :: any
		end
	),
} & StaticFunctions

type Fields = {
	 
	name: string,
	isSelected: boolean,
	isEnabled: boolean,
	totalNotices: number,
	locked: boolean,

	 
	selected: Signal<EventSource>,
	deselected: Signal<EventSource>,
	toggled: Signal<boolean, EventSource>,
	viewingStarted: Signal,
	viewingEnded: Signal,
	notified: Signal,
}

export type Icon = Methods & StaticFunctions  

export type StaticIcon = {
	new: typeof(
		 


		function(): Icon
			return (nil :: any) :: Icon
		end
	),
} & StaticFunctions

return {}
end

__BUNDLED_MODULES["Features/Themes/Classic"] = function()
 
 
 
 


return {
	{"Selection", "Size", UDim2.new(1, -6, 1, -5)},
	{"Selection", "Position", UDim2.new(0, 3, 0, 3)},
	
	{"Widget", "MinimumWidth", 32, "Deselected"},
	{"Widget", "MinimumHeight", 32, "Deselected"},
	{"Widget", "BorderSize", 0, "Deselected"},
	{"IconCorners", "CornerRadius", UDim.new(0, 9), "Deselected"},
	{"IconButton", "BackgroundTransparency", 0.5, "Deselected"},
	{"IconLabel", "TextSize", 14, "Deselected"},
	{"Dropdown", "BackgroundTransparency", 0.5, "Deselected"},
	{"Notice", "Position", UDim2.new(1, -12, 0, -3), "Deselected"},
	{"Notice", "Size", UDim2.new(0, 15, 0, 15), "Deselected"},
	{"NoticeLabel", "TextSize", 11, "Deselected"},
	
	{"IconSpot", "BackgroundColor3", Color3.fromRGB(0, 0, 0), "Selected"},
	{"IconSpot", "BackgroundTransparency", 0.702, "Selected"},
	{"IconSpotGradient", "Enabled", false, "Selected"},
	{"IconOverlay", "BackgroundTransparency", 0.97, "Selected"},
	
}
end

__BUNDLED_MODULES["Elements/Container"] = function()
local hasBecomeOldTheme = false
local previousInsetHeight = 0
return function(Icon)
	
	 
	 
	local GuiService = game:GetService("GuiService")
	local Players =  game:GetService("Players")
	local UserInputService = game:GetService("UserInputService")
	local container = {}
	local Signal = __BUNDLED_MODULES["Packages/GoodSignal"]()
	local insetChanged = Signal.new()
	local guiInset = GuiService:GetGuiInset()
	local startInset = 0
	local yDownOffset = 0
	local ySizeOffset = 0
	local checkCount = 0
	local isConsoleScreen = false
	local isUsingVR = false
	local function checkInset(status)
		local currentHeight = GuiService.TopbarInset.Height
		local isOldTopbar = currentHeight <= 36
		

		 
		 
		 
		isConsoleScreen = GuiService:IsTenFootInterface()
		isUsingVR = UserInputService.VREnabled
		Icon.isOldTopbar = isOldTopbar
		checkCount += 1
		if currentHeight == 0 and status == nil then
			__hubDefer(function()
				task.wait(8)
				checkInset("ForceConvertToOld")
			end)
		elseif checkCount == 1 then
			__hubDelay(5, function()
				if checkCount == 1 then
					checkInset()
				end
			end)
		end

		 
		if Icon.isOldTopbar and not isConsoleScreen and not isUsingVR and hasBecomeOldTheme == false and (currentHeight ~= 0 or status == "ForceConvertToOld") then
			hasBecomeOldTheme = true
			__hubDefer(function()
				 
				local Classic = __BUNDLED_MODULES["Features/Themes/Classic"]()
				Icon.modifyBaseTheme(Classic)

				 
				local function decideToHideTopbar()
					if GuiService.MenuIsOpen then
						Icon.setTopbarEnabled(false, true)
					else
						Icon.setTopbarEnabled()
					end
				end
				__hubConnect(GuiService:GetPropertyChangedSignal("MenuIsOpen"), decideToHideTopbar)
				decideToHideTopbar()
			end)
		end

		 
		guiInset = GuiService:GetGuiInset()
		startInset = if isOldTopbar then 12 else guiInset.Y - 50
		yDownOffset = if isOldTopbar then 2 else 0  
		ySizeOffset = -2
		if isConsoleScreen then
			startInset = 10
			yDownOffset = 0  
		end
		if GuiService.TopbarInset.Height == 0 and not hasBecomeOldTheme then
			yDownOffset += 13
			ySizeOffset = 50
		end

		 
		insetChanged:Fire(guiInset)
		local insetHeight = guiInset.Y
		if insetHeight ~= previousInsetHeight then
			previousInsetHeight = insetHeight
			__hubDefer(function()
				Icon.insetHeightChanged:Fire(insetHeight)
			end)
		end
		
	end
	__hubConnect(GuiService:GetPropertyChangedSignal("TopbarInset"), checkInset)
	checkInset("FirstTime")

	local screenGui = Instance.new("ScreenGui")
	__hubConnect(insetChanged, function()
		screenGui:SetAttribute("StartInset", startInset)
	end)
	screenGui.Name = "TopbarStandard"
	screenGui.Enabled = true
	screenGui.DisplayOrder = Icon.baseDisplayOrder
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.IgnoreGuiInset = true
	screenGui.ResetOnSpawn = false
	screenGui.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
	container[screenGui.Name] = screenGui
	__hubConnect(Icon.baseDisplayOrderChanged, function()
		screenGui.DisplayOrder = Icon.baseDisplayOrder
	end)

	local holders = Instance.new("Frame")
	holders.Name = "Holders"
	holders.BackgroundTransparency = 1
	__hubConnect(insetChanged, function()
		local holderY = if isUsingVR then 36 else 56
		local holderSize = if isConsoleScreen then UDim2.new(1, 0, 0, holderY) else UDim2.new(1, 0, 1, ySizeOffset)
		holders.Position = UDim2.new(0, 0, 0, yDownOffset)
		holders.Size = holderSize
	end)
	holders.Visible = true
	holders.ZIndex = 1
	holders.Parent = screenGui
	
	local screenGuiCenter = screenGui:Clone()
	local holdersCenter = screenGuiCenter.Holders
	local function updateCenteredHoldersHeight()
		holdersCenter.Size = UDim2.new(1, 0, 0, GuiService.TopbarInset.Height+ySizeOffset)
	end
	screenGuiCenter.Name = "TopbarCentered"
	screenGuiCenter.DisplayOrder = Icon.baseDisplayOrder
	screenGuiCenter.ScreenInsets = Enum.ScreenInsets.None
	__hubConnect(Icon.baseDisplayOrderChanged, function()
		screenGuiCenter.DisplayOrder = Icon.baseDisplayOrder
	end)
	container[screenGuiCenter.Name] = screenGuiCenter
	
	__hubConnect(insetChanged, updateCenteredHoldersHeight)
	updateCenteredHoldersHeight()
	
	local screenGuiClipped = screenGui:Clone()
	screenGuiClipped.Name = screenGuiClipped.Name.."Clipped"
	screenGuiClipped.DisplayOrder = (Icon.baseDisplayOrder + 1)
	__hubConnect(Icon.baseDisplayOrderChanged, function()
		screenGuiClipped.DisplayOrder = (Icon.baseDisplayOrder + 1)
	end)
	container[screenGuiClipped.Name] = screenGuiClipped
	
	local screenGuiCenterClipped = screenGuiCenter:Clone()
	screenGuiCenterClipped.Name = screenGuiCenterClipped.Name.."Clipped"
	screenGuiCenterClipped.DisplayOrder = (Icon.baseDisplayOrder + 1)
	__hubConnect(Icon.baseDisplayOrderChanged, function()
		screenGuiCenterClipped.DisplayOrder = (Icon.baseDisplayOrder + 1)
	end)
	container[screenGuiCenterClipped.Name] = screenGuiCenterClipped
	
	local holderReduction = -24
	local left = Instance.new("ScrollingFrame")
	left:SetAttribute("IsAHolder", true)
	left.Name = "Left"
	__hubConnect(insetChanged, function()
		left.Position = UDim2.fromOffset(startInset, 0)
	end)
	left.Size = UDim2.new(1, holderReduction, 1, 0)
	left.BackgroundTransparency = 1
	left.Visible = true
	left.ZIndex = 1
	left.Active = false
	left.ClipsDescendants = true
	left.HorizontalScrollBarInset = Enum.ScrollBarInset.None
	left.CanvasSize = UDim2.new(0, 0, 1, -1)  
	left.AutomaticCanvasSize = Enum.AutomaticSize.X
	left.ScrollingDirection = Enum.ScrollingDirection.X
	left.ScrollBarThickness = 0
	left.BorderSizePixel = 0
	left.Selectable = false
	left.ScrollingEnabled = false 
	left.ElasticBehavior = Enum.ElasticBehavior.Never
	left.Parent = holders
	
	local UIListLayout = Instance.new("UIListLayout")
	__hubConnect(insetChanged, function()
		UIListLayout.Padding = UDim.new(0, startInset)
	end)
	UIListLayout.FillDirection = Enum.FillDirection.Horizontal
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	UIListLayout.Parent = left
	
	local center = left:Clone()
	__hubConnect(insetChanged, function()
		center.UIListLayout.Padding = UDim.new(0, startInset)
	end)
	center.ScrollingEnabled = false
	center.UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	center.Name = "Center"
	center.Parent = holdersCenter
	
	local right = left:Clone()
	__hubConnect(insetChanged, function()
		right.UIListLayout.Padding = UDim.new(0, startInset)
	end)
	right.UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	right.Name = "Right"
	right.AnchorPoint = Vector2.new(1, 0)
	right.Position = UDim2.new(1, -12, 0, 0)
	right.Parent = holders

	 
	insetChanged:Fire(guiInset)

	return container
end
end

__BUNDLED_MODULES["Attribute"] = function()
 



















return {}
end

__BUNDLED_MODULES["Elements/Menu"] = function()
return function(icon)

	local menu = Instance.new("ScrollingFrame")
	menu.Name = "Menu"
	menu.BackgroundTransparency = 1
	menu.Visible = true
	menu.ZIndex = 1
	menu.Size = UDim2.fromScale(1, 1)
	menu.ClipsDescendants = true
	menu.TopImage = ""
	menu.BottomImage = ""
	menu.HorizontalScrollBarInset = Enum.ScrollBarInset.Always
	menu.CanvasSize = UDim2.new(0, 0, 1, -1)  
	menu.ScrollingEnabled = true
	menu.ScrollingDirection = Enum.ScrollingDirection.X
	menu.ZIndex = 20
	menu.ScrollBarThickness = 3
	menu.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
	menu.ScrollBarImageTransparency = 0.8
	menu.BorderSizePixel = 0
	menu.Selectable = false
	
	local Icon = icon._iconRef
	local uiListLayoutSource
	do
		local override = Icon.topbarHoldersOverride
		local holder = override and (override.Left or override.Center or override.Right)
		uiListLayoutSource = holder and holder:FindFirstChildWhichIsA("UIListLayout")
		if not uiListLayoutSource then
			uiListLayoutSource = Icon.container.TopbarStandard:FindFirstChild("UIListLayout", true)
		end
	end
	local menuUIListLayout = uiListLayoutSource:Clone()
	menuUIListLayout.Name = "MenuUIListLayout"
	menuUIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	menuUIListLayout.Parent = menu

	local menuGap = Instance.new("Frame")
	menuGap.Name = "MenuGap"
	menuGap.BackgroundTransparency = 1
	menuGap.Visible = false
	menuGap.AnchorPoint = Vector2.new(0, 0.5)
	menuGap.ZIndex = 5
	menuGap.Parent = menu
	
	local hasStartedMenu = false
	local Themes = __BUNDLED_MODULES["Features/Themes"]()
	local function totalChildrenChanged()
		
		local menuJanitor = icon.menuJanitor
		local totalIcons = #icon.menuIcons
		if hasStartedMenu then
			if totalIcons <= 0 then
				menuJanitor:Cleanup()
				hasStartedMenu = false
			end
			return
		end
		hasStartedMenu = true
		
		 
		menuJanitor:add(__hubConnect(icon.toggled, function()
			if #icon.menuIcons > 0 then
				icon.updateSize:Fire()
			end
		end))
		
		 
		local _, modificationUID = icon:modifyTheme({
			{"Menu", "Active", true},
		})
		__hubDefer(function()
			menuJanitor:add(function()
				icon:removeModification(modificationUID)
			end)
		end)
		
		 
		 
		 
		local previousCanvasX = menu.AbsoluteCanvasSize.X
		local function rightAlignCanvas()
			if icon.alignment == "Right" then
				local newCanvasX = menu.AbsoluteCanvasSize.X
				local difference = previousCanvasX - newCanvasX
				previousCanvasX = newCanvasX
				menu.CanvasPosition = Vector2.new(menu.CanvasPosition.X - difference, 0)
			end
		end
		menuJanitor:add(__hubConnect(icon.selected, rightAlignCanvas))
		menuJanitor:add(__hubConnect(menu:GetPropertyChangedSignal("AbsoluteCanvasSize"), rightAlignCanvas))
		
		 
		local stateGroup = icon:getStateGroup()
		local imageDeselected = Themes.getThemeValue(stateGroup, "IconImage", "Image", "Deselected")
		local imageSelected = Themes.getThemeValue(stateGroup, "IconImage", "Image", "Selected")
		if imageDeselected == imageSelected then
			local fontLink = "rbxasset://fonts/families/FredokaOne.json"
			local fontFace = Font.new(fontLink, Enum.FontWeight.Light, Enum.FontStyle.Normal)
			icon:removeModificationWith("IconLabel", "Text", "Viewing")
			icon:removeModificationWith("IconLabel", "Image", "Viewing")
			icon:modifyTheme({
				{"IconLabel", "FontFace", fontFace, "Selected"},
				{"IconLabel", "Text", "X", "Selected"},
				{"IconLabel", "TextSize", 20, "Selected"},
				{"IconLabel", "TextStrokeTransparency", 0.8, "Selected"},
				{"IconImage", "Image", "", "Selected"},
			})
		end

		 
		local menuGap = icon:getInstance("MenuGap")
		local function updateAlignent()
			local alignment = icon.alignment
			local spotIndex = -99999
			local gapIndex = -99998
			if alignment == "Right" then
				spotIndex = 99999
				gapIndex = 99998
			end
			icon:modifyTheme({"IconSpot", "LayoutOrder", spotIndex})
			menuGap.LayoutOrder = gapIndex
		end
		menuJanitor:add(__hubConnect(icon.alignmentChanged, updateAlignent))
		updateAlignent()
		
		 
		 
		__hubConnect(menu:GetAttributeChangedSignal("MenuCanvasWidth"), function()
			local canvasWidth = menu:GetAttribute("MenuCanvasWidth")
			local canvasY = menu.CanvasSize.Y
			menu.CanvasSize = UDim2.new(0, canvasWidth, canvasY.Scale, canvasY.Offset)
		end)
		menuJanitor:add(__hubConnect(icon.updateMenu, function()
			local maxIcons = menu:GetAttribute("MaxIcons")
			if not maxIcons then
				return
			end
			local orderedInstances = {}
			for _, child in pairs(menu:GetChildren()) do
				local widgetUID = child:GetAttribute("WidgetUID")
				if widgetUID and child.Visible then
					table.insert(orderedInstances, {child, child.AbsolutePosition.X})
				end
			end
			table.sort(orderedInstances, function(groupA, groupB)
				return groupA[2] < groupB[2]
			end)
			local totalWidth = 0
			for i = 1, maxIcons do
				local group = orderedInstances[i]
				if not group then
					break
				end
				local child = group[1]
				local width = child.AbsoluteSize.X + menuUIListLayout.Padding.Offset
				totalWidth += width
			end
			menu:SetAttribute("MenuWidth", totalWidth)
		end))
		local function startMenuUpdate()
			__hubDelay(0.1, function()
				icon.startMenuUpdate:Fire()
			end)
		end
		menuJanitor:add(__hubConnect(menu.ChildAdded, startMenuUpdate))
		menuJanitor:add(__hubConnect(menu.ChildRemoved, startMenuUpdate))
		menuJanitor:add(__hubConnect(menu:GetAttributeChangedSignal("MaxIcons"), startMenuUpdate))
		menuJanitor:add(__hubConnect(menu:GetAttributeChangedSignal("MaxWidth"), startMenuUpdate))
		startMenuUpdate()
	end
	
	__hubConnect(icon.menuChildAdded, totalChildrenChanged)
	__hubConnect(icon.menuSet, function(arrayOfIcons)
		 
		for i, otherIconUID in pairs(icon.menuIcons) do
			local otherIcon = Icon.getIconByUID(otherIconUID)
			otherIcon:destroy()
		end
		 
		if type(arrayOfIcons) == "table" then
			for i, otherIcon in pairs(arrayOfIcons) do
				otherIcon:joinMenu(icon)
			end
		end
	end)
	
	return menu
end
end

__BUNDLED_MODULES["Elements/Widget"] = function()
 
 
 
 

return function(icon, Icon)

	local widget = Instance.new("Frame")
	widget:SetAttribute("WidgetUID", icon.UID)
	widget.Name = "Widget"
	widget.BackgroundTransparency = 1
	widget.Visible = true
	widget.ZIndex = 20
	widget.Active = false
	widget.ClipsDescendants = true

	local button = Instance.new("Frame")
	button.Name = "IconButton"
	button.Visible = true
	button.ZIndex = 2
	button.BorderSizePixel = 0
	button.Parent = widget
	button.ClipsDescendants = true
	button.Active = false  
	__hubConnect(icon.deselected, function()
		button.ClipsDescendants = true
		__hubDelay(0.2, function()
			if icon.isSelected then
				button.ClipsDescendants = false
			end
		end)
	end)

	 
	local GuiService = game:GetService("GuiService")
	icon:setBehaviour("IconButton", "BackgroundTransparency", function(value)
		local preference = GuiService.PreferredTransparency
		local newValue = value * preference
		if value == 1 then
			return value
		end
		return newValue
	end)
	icon.janitor:add(__hubConnect(GuiService:GetPropertyChangedSignal("PreferredTransparency"), function()
		icon:refreshAppearance(button, "BackgroundTransparency")
	end))

	local iconCorner = Instance.new("UICorner")
	iconCorner:SetAttribute("Collective", "IconCorners")
	iconCorner.Name = "UICorner"
	iconCorner.Parent = button

	local menu = __BUNDLED_MODULES["Elements/Menu"]()(icon)
	local menuUIListLayout = menu.MenuUIListLayout
	local menuGap = menu.MenuGap
	menu.Parent = button

	local iconSpot = Instance.new("Frame")
	iconSpot.Name = "IconSpot"
	iconSpot.BackgroundColor3 = Color3.fromRGB(225, 225, 225)
	iconSpot.BackgroundTransparency = 0.9
	iconSpot.Visible = true
	iconSpot.AnchorPoint = Vector2.new(0, 0.5)
	iconSpot.ZIndex = 5
	iconSpot.Parent = menu

	local iconSpotCorner = iconCorner:Clone()
	iconSpotCorner.Parent = iconSpot

	local overlay = iconSpot:Clone()
	overlay.UICorner.Name = "OverlayUICorner"
	overlay.Name = "IconOverlay"
	overlay.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	overlay.ZIndex = iconSpot.ZIndex + 1
	overlay.Size = UDim2.new(1, 0, 1, 0)
	overlay.Position = UDim2.new(0, 0, 0, 0)
	overlay.AnchorPoint = Vector2.new(0, 0)
	overlay.Visible = false
	overlay.Parent = iconSpot

	local clickRegion = Instance.new("TextButton")
	clickRegion:SetAttribute("CorrespondingIconUID", icon.UID)
	clickRegion.Name = "ClickRegion"
	clickRegion.BackgroundTransparency = 1
	clickRegion.Visible = true
	clickRegion.Text = ""
	clickRegion.ZIndex = 20
	clickRegion.Selectable = true
	clickRegion.SelectionGroup = true
	clickRegion.Parent = iconSpot
	
	local Gamepad = __BUNDLED_MODULES["Features/Gamepad"]()
	Gamepad.registerButton(clickRegion)

	local clickRegionCorner = iconCorner:Clone()
	clickRegionCorner.Parent = clickRegion

	local contents = Instance.new("Frame")
	contents.Name = "Contents"
	contents.BackgroundTransparency = 1
	contents.Size = UDim2.fromScale(1, 1)
	contents.Parent = iconSpot

	local contentsList = Instance.new("UIListLayout")
	contentsList.Name = "ContentsList"
	contentsList.FillDirection = Enum.FillDirection.Horizontal
	contentsList.VerticalAlignment = Enum.VerticalAlignment.Center
	contentsList.SortOrder = Enum.SortOrder.LayoutOrder
	contentsList.VerticalFlex = Enum.UIFlexAlignment.SpaceEvenly
	contentsList.Padding = UDim.new(0, 3)
	contentsList.Parent = contents

	local paddingLeft = Instance.new("Frame")
	paddingLeft.Name = "PaddingLeft"
	paddingLeft.LayoutOrder = 1
	paddingLeft.ZIndex = 5
	paddingLeft.BorderColor3 = Color3.fromRGB(0, 0, 0)
	paddingLeft.BackgroundTransparency = 1
	paddingLeft.BorderSizePixel = 0
	paddingLeft.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	paddingLeft.Parent = contents

	local paddingCenter = Instance.new("Frame")
	paddingCenter.Name = "PaddingCenter"
	paddingCenter.LayoutOrder = 3
	paddingCenter.ZIndex = 5
	paddingCenter.Size = UDim2.new(0, 0, 1, 0)
	paddingCenter.BorderColor3 = Color3.fromRGB(0, 0, 0)
	paddingCenter.BackgroundTransparency = 1
	paddingCenter.BorderSizePixel = 0
	paddingCenter.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	paddingCenter.Parent = contents

	local paddingRight = Instance.new("Frame")
	paddingRight.Name = "PaddingRight"
	paddingRight.LayoutOrder = 5
	paddingRight.ZIndex = 5
	paddingRight.BorderColor3 = Color3.fromRGB(0, 0, 0)
	paddingRight.BackgroundTransparency = 1
	paddingRight.BorderSizePixel = 0
	paddingRight.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	paddingRight.Parent = contents

	local iconLabelContainer = Instance.new("Frame")
	iconLabelContainer.Name = "IconLabelContainer"
	iconLabelContainer.LayoutOrder = 4
	iconLabelContainer.ZIndex = 3
	iconLabelContainer.AnchorPoint = Vector2.new(0, 0.5)
	iconLabelContainer.Size = UDim2.new(0, 0, 0.5, 0)
	iconLabelContainer.BackgroundTransparency = 1
	iconLabelContainer.Position = UDim2.new(0.5, 0, 0.5, 0)
	iconLabelContainer.Parent = contents

	local iconLabel = Instance.new("TextLabel")
	local viewportX = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 1280)+200
	iconLabel.Name = "IconLabel"
	iconLabel.LayoutOrder = 4
	iconLabel.ZIndex = 15
	iconLabel.AnchorPoint = Vector2.new(0, 0)
	iconLabel.Size = UDim2.new(0, viewportX, 1, 0)
	iconLabel.ClipsDescendants = false
	iconLabel.BackgroundTransparency = 1
	iconLabel.Position = UDim2.fromScale(0, 0)
	iconLabel.RichText = true
	iconLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	iconLabel.TextXAlignment = Enum.TextXAlignment.Left
	iconLabel.Text = ""
	iconLabel.TextWrapped = true
	iconLabel.TextWrap = true
	iconLabel.TextScaled = false
	iconLabel.Active = false
	iconLabel.AutoLocalize = true
	iconLabel.Parent = iconLabelContainer

	local iconImage = Instance.new("ImageLabel")
	iconImage.Name = "IconImage"
	iconImage.LayoutOrder = 2
	iconImage.ZIndex = 15
	iconImage.AnchorPoint = Vector2.new(0, 0.5)
	iconImage.Size = UDim2.new(0, 0, 0.5, 0)
	iconImage.BackgroundTransparency = 1
	iconImage.Position = UDim2.new(0, 11, 0.5, 0)
	iconImage.ScaleType = Enum.ScaleType.Stretch
	iconImage.Active = false
	iconImage.Parent = contents

	local iconImageCorner = iconCorner:Clone()
	iconImageCorner:SetAttribute("Collective", nil)
	iconImageCorner.CornerRadius = UDim.new(0, 0)
	iconImageCorner.Name = "IconImageCorner"
	iconImageCorner.Parent = iconImage

	local TweenService = game:GetService("TweenService")
	local resizingCount = 0
	local function handleLabelAndImageChangesUnstaggered(forceUpdateString)

		 
		 
		 
		 
		 
		__hubDefer(function()
			local indicator = icon.indicator
			local usingIndicator = indicator and indicator.Visible
			local usingText = usingIndicator or iconLabel.Text ~= ""
			local usingImage = iconImage.Image ~= "" and iconImage.Image ~= nil
			local _alignment = Enum.HorizontalAlignment.Center
			local NORMAL_BUTTON_SIZE = UDim2.fromScale(1, 1)
			local buttonSize = NORMAL_BUTTON_SIZE
			if usingImage and not usingText then
				iconLabelContainer.Visible = false
				iconImage.Visible = true
				paddingLeft.Visible = false
				paddingCenter.Visible = false
				paddingRight.Visible = false
			elseif not usingImage and usingText then
				iconLabelContainer.Visible = true
				iconImage.Visible = false
				paddingLeft.Visible = true
				paddingCenter.Visible = false
				paddingRight.Visible = true
			elseif usingImage and usingText then
				iconLabelContainer.Visible = true
				iconImage.Visible = true
				paddingLeft.Visible = true
				paddingCenter.Visible = not usingIndicator
				paddingRight.Visible = not usingIndicator
				_alignment = Enum.HorizontalAlignment.Left
			end
			button.Size = buttonSize

			local function getItemWidth(item)
				local targetWidth = item:GetAttribute("TargetWidth") or item.AbsoluteSize.X
				return targetWidth
			end
			local contentsPadding = contentsList.Padding.Offset
			local initialWidgetWidth = contentsPadding  
			local textWidth = iconLabel.TextBounds.X
			iconLabelContainer.Size = UDim2.new(0, textWidth, iconLabel.Size.Y.Scale, 0)
			for _, child in pairs(contents:GetChildren()) do
				if child:IsA("GuiObject") and child.Visible == true then
					local itemWidth = getItemWidth(child)
					initialWidgetWidth += itemWidth + contentsPadding
				end
			end
			local widgetMinimumWidth = widget:GetAttribute("MinimumWidth") or 0
			local widgetMinimumHeight = widget:GetAttribute("MinimumHeight") or 0
			local widgetBorderSize = widget:GetAttribute("BorderSize") or 0
			local widgetWidth = math.clamp(initialWidgetWidth, widgetMinimumWidth, viewportX)
			local menuIcons = icon.menuIcons
			local additionalWidth = 0
			local hasMenu = #menuIcons > 0
			local showMenu = hasMenu and icon.isSelected
			if showMenu then
				for _, frame in pairs(menu:GetChildren()) do
					if frame ~= iconSpot and frame:IsA("GuiObject") and frame.Visible then
						additionalWidth += getItemWidth(frame) + menuUIListLayout.Padding.Offset
					end
				end
				if not iconSpot.Visible then
					widgetWidth -= (getItemWidth(iconSpot) + menuUIListLayout.Padding.Offset*2 + widgetBorderSize)
				end
				additionalWidth -= (widgetBorderSize*0.5)
				widgetWidth += additionalWidth - (widgetBorderSize*0.75)
			end
			menuGap.Visible = showMenu and iconSpot.Visible
			local desiredWidth = widget:GetAttribute("DesiredWidth")
			if desiredWidth and widgetWidth < desiredWidth then
				widgetWidth = desiredWidth
			end

			icon.updateMenu:Fire()
			local preWidth = math.max(widgetWidth-additionalWidth, widgetMinimumWidth)
			local spotWidth = preWidth-(widgetBorderSize*2)
			local menuWidth = menu:GetAttribute("MenuWidth")
			local totalMenuWidth = menuWidth and menuWidth + spotWidth + menuUIListLayout.Padding.Offset + 10
			if totalMenuWidth then
				local maxWidth = menu:GetAttribute("MaxWidth")
				if maxWidth then
					totalMenuWidth = math.max(maxWidth, widgetMinimumWidth)
				end
				menu:SetAttribute("MenuCanvasWidth", widgetWidth)
				if totalMenuWidth < widgetWidth then
					widgetWidth = totalMenuWidth
				end
			end

			local style = Enum.EasingStyle.Quint
			local direction = Enum.EasingDirection.Out
			local spotWidthMax = math.max(spotWidth, getItemWidth(iconSpot), iconSpot.AbsoluteSize.X)
			local widgetWidthMax = math.max(widgetWidth, getItemWidth(widget), widget.AbsoluteSize.X)
			local SPEED = 750
			local spotTweenInfo = TweenInfo.new(spotWidthMax/SPEED, style, direction)
			local widgetTweenInfo = TweenInfo.new(widgetWidthMax/SPEED, style, direction)
			TweenService:Create(iconSpot, spotTweenInfo, {
				Position = UDim2.new(0, widgetBorderSize, 0.5, 0),
				Size = UDim2.new(0, spotWidth, 1, -widgetBorderSize*2),
			}):Play()
			TweenService:Create(clickRegion, spotTweenInfo, {
				Size = UDim2.new(0, spotWidth, 1, 0),
			}):Play()
			local newWidgetSize = UDim2.fromOffset(widgetWidth, widgetMinimumHeight)
			local updateInstantly = widget.Size.Y.Offset ~= widgetMinimumHeight
			if updateInstantly then
				widget.Size = newWidgetSize
			end
			widget:SetAttribute("TargetWidth", newWidgetSize.X.Offset)
			local movingTween = TweenService:Create(widget, widgetTweenInfo, {
				Size = newWidgetSize,
			})
			movingTween:Play()
			resizingCount += 1
			for i = 1, widgetTweenInfo.Time * 100 do
				__hubDelay(i/100, function()
					Icon.iconChanged:Fire(icon)
				end)
			end
			__hubDelay(widgetTweenInfo.Time-0.2, function()
				resizingCount -= 1
				__hubDefer(function()
					if resizingCount == 0 then
						icon.resizingComplete:Fire()
					end
				end)
			end)
			icon:updateParent()
		end)
	end
	local Utility = __BUNDLED_MODULES["Utility"]()
	local handleLabelAndImageChanges = Utility.createStagger(0.01, handleLabelAndImageChangesUnstaggered)
	local firstTimeSettingFontFace = true
	icon:setBehaviour("IconLabel", "Text", handleLabelAndImageChanges)
	icon:setBehaviour("IconLabel", "FontFace", function(value)
		local previousFontFace = iconLabel.FontFace
		if previousFontFace == value then
			return
		end
		__hubSpawn(function()
			 







			 
			 
			 
			handleLabelAndImageChanges()
			if firstTimeSettingFontFace then
				firstTimeSettingFontFace = false
				for i = 1, 10 do
					task.wait(1)
					handleLabelAndImageChanges()
				end
			end
		end)
	end)
	local function updateBorderSize()
		__hubDefer(function()
			local borderOffset = widget:GetAttribute("BorderSize") or 0
			local alignment = icon.alignment
			local alignmentOffset = (iconSpot.Visible == false and 0) or (alignment == "Right" and -borderOffset) or borderOffset
			menu.Position = UDim2.new(0, alignmentOffset, 0, 0)
			menuGap.Size = UDim2.fromOffset(borderOffset, 0)
			menuUIListLayout.Padding = UDim.new(0, 0)
			handleLabelAndImageChanges()
		end)
	end
	icon:setBehaviour("Widget", "BorderSize", updateBorderSize)
	icon:setBehaviour("IconSpot", "Visible", updateBorderSize)
	__hubConnect(icon.startMenuUpdate, handleLabelAndImageChanges)
	__hubConnect(icon.updateSize, handleLabelAndImageChanges)
	icon:setBehaviour("ContentsList", "HorizontalAlignment", handleLabelAndImageChanges)
	icon:setBehaviour("Widget", "Visible", handleLabelAndImageChanges)
	icon:setBehaviour("Widget", "DesiredWidth", handleLabelAndImageChanges)
	icon:setBehaviour("Widget", "MinimumWidth", handleLabelAndImageChanges)
	icon:setBehaviour("Widget", "MinimumHeight", handleLabelAndImageChanges)
	icon:setBehaviour("Indicator", "Visible", handleLabelAndImageChanges)
	icon:setBehaviour("IconImageRatio", "AspectRatio", handleLabelAndImageChanges)
	icon:setBehaviour("IconImage", "Image", function(value)
		local textureId = (tonumber(value) and "http://www.roblox.com/asset/?id="..value) or value or ""
		if iconImage.Image ~= textureId then
			handleLabelAndImageChanges()
		end
		return textureId
	end)
	__hubConnect(icon.alignmentChanged, function(newAlignment)
		if newAlignment == "Center" then
			newAlignment = "Left"
		end
		menuUIListLayout.HorizontalAlignment = Enum.HorizontalAlignment[newAlignment]
		updateBorderSize()
	end)

	 
	local Players = game:GetService("Players")
	local localPlayer = Players.LocalPlayer
	local lastLocaleId = localPlayer.LocaleId
	icon.janitor:add(__hubConnect(localPlayer:GetPropertyChangedSignal("LocaleId"), function()
		__hubDelay(0.2, function()
			local newLocaleId = localPlayer.LocaleId
			if newLocaleId ~= lastLocaleId then
				lastLocaleId = newLocaleId
				icon:refresh()
				task.wait(0.5)
				icon:refresh()
			end
		end)
	end))
	
	local iconImageScale = Instance.new("NumberValue")
	iconImageScale.Name = "IconImageScale"
	iconImageScale.Parent = iconImage
	__hubConnect(iconImageScale:GetPropertyChangedSignal("Value"), function()
		iconImage.Size = UDim2.new(iconImageScale.Value, 0, iconImageScale.Value, 0)
	end)

	local UIAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	UIAspectRatioConstraint.Name = "IconImageRatio"
	UIAspectRatioConstraint.AspectType = Enum.AspectType.FitWithinMaxSize
	UIAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
	UIAspectRatioConstraint.Parent = iconImage

	local iconGradient = Instance.new("UIGradient")
	iconGradient.Name = "IconGradient"
	iconGradient.Enabled = true
	iconGradient.Parent = button

	local iconSpotGradient = Instance.new("UIGradient")
	iconSpotGradient.Name = "IconSpotGradient"
	iconSpotGradient.Enabled = true
	iconSpotGradient.Parent = iconSpot

	return widget
end
end

__BUNDLED_MODULES["Elements/Notice"] = function()
return function(icon, Icon)

	local notice = Instance.new("Frame")
	notice.Name = "Notice"
	notice.ZIndex = 25
	notice.AutomaticSize = Enum.AutomaticSize.X
	notice.BorderColor3 = Color3.fromRGB(0, 0, 0)
	notice.BorderSizePixel = 0
	notice.BackgroundTransparency = 0.1
	notice.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	notice.Visible = false
	notice.Parent = icon.widget

	local UICorner = Instance.new("UICorner")
	UICorner.CornerRadius = UDim.new(1, 0)
	UICorner.Parent = notice

	local UIStroke = Instance.new("UIStroke")
	UIStroke.Parent = notice

	local noticeLabel = Instance.new("TextLabel")
	noticeLabel.Name = "NoticeLabel"
	noticeLabel.ZIndex = 26
	noticeLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	noticeLabel.AutomaticSize = Enum.AutomaticSize.X
	noticeLabel.Size = UDim2.new(1, 0, 1, 0)
	noticeLabel.BackgroundTransparency = 1
	noticeLabel.Position = UDim2.new(0.5, 0, 0.515, 0)
	noticeLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	noticeLabel.FontSize = Enum.FontSize.Size14
	noticeLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
	noticeLabel.Text = "1"
	noticeLabel.TextWrapped = true
	noticeLabel.TextWrap = true
	noticeLabel.Font = Enum.Font.Arial
	noticeLabel.Parent = notice
	
	local Janitor = __BUNDLED_MODULES["Packages/Janitor"]()
	local Signal = __BUNDLED_MODULES["Packages/GoodSignal"]()
	local Utility = __BUNDLED_MODULES["Utility"]()
	__hubConnect(icon.noticeChanged, function(totalNotices)

		 
		if not totalNotices then
			return
		end
		local exceeded99 = totalNotices > 99
		local noticeDisplay = (exceeded99 and "99+") or totalNotices
		noticeLabel.Text = noticeDisplay
		if exceeded99 then
			noticeLabel.TextSize = 11
		end

		 
		local enabled = true
		if totalNotices < 1 then
			enabled = false
		end
		local parentIcon = Icon.getIconByUID(icon.parentIconUID)
		local dropdownOrMenuActive = #icon.dropdownIcons > 0 or #icon.menuIcons > 0
		if icon.isSelected and dropdownOrMenuActive then
			enabled = false
		elseif parentIcon and not parentIcon.isSelected then
			enabled = false
		end
		Utility.setVisible(notice, enabled, "NoticeHandler")

	end)
	__hubConnect(icon.noticeStarted, function(customClearSignal, noticeId)
	
		if not customClearSignal then
			customClearSignal = icon.deselected
		end
		local parentIcon = Icon.getIconByUID(icon.parentIconUID)
		if parentIcon then
			parentIcon:notify(customClearSignal)
		end
		
		local noticeJanitor = icon.janitor:add(Janitor.new())
		local noticeComplete = noticeJanitor:add(Signal.new())
		noticeJanitor:add(__hubConnect(icon.endNotices, function()
			noticeComplete:Fire()
		end))
		noticeJanitor:add(__hubConnect(customClearSignal, function()
			noticeComplete:Fire()
		end))
		noticeId = noticeId or Utility.generateUID()
		icon.notices[noticeId] = {
			completeSignal = noticeComplete,
			clearNoticeEvent = customClearSignal,
		}
		local function updateNotice()
			icon.noticeChanged:Fire(icon.totalNotices)
		end
		icon.notified:Fire(noticeId)
		icon.totalNotices += 1
		updateNotice()
		noticeComplete:Once(function()
			noticeJanitor:destroy()
			icon.totalNotices -= 1
			icon.notices[noticeId] = nil
			updateNotice()
		end)
	end)
	
	 
	notice:SetAttribute("ClipToJoinedParent", true)
	icon:clipOutside(notice)
	
	return notice
end
end

__BUNDLED_MODULES["Elements/Caption"] = function()
local CAPTION_COLOR = Color3.fromRGB(39, 41, 48)
local TEXT_SIZE = 15
return function(icon)

	 
	 
	local clickRegion = icon:getInstance("ClickRegion")
	local caption = Instance.new("CanvasGroup")
	caption.Name = "Caption"
	caption.AnchorPoint = Vector2.new(0.5, 0)
	caption.BackgroundTransparency = 1
	caption.BorderSizePixel = 0
	caption.GroupTransparency = 1
	caption.Position = UDim2.fromOffset(0, 0)
	caption.Visible = true
	caption.ZIndex = 30
	caption.Parent = clickRegion

	local box = Instance.new("Frame")
	box.Name = "Box"
	box.AutomaticSize = Enum.AutomaticSize.XY
	box.BackgroundColor3 = CAPTION_COLOR
	box.Position = UDim2.fromOffset(4, 7)
	box.ZIndex = 12
	box.Parent = caption

	local header = Instance.new("TextLabel")
	header.Name = "Header"
	header.FontFace = Font.new(
		"rbxasset://fonts/families/BuilderSans.json",
		Enum.FontWeight.Medium,
		Enum.FontStyle.Normal
	)
	header.Text = "Caption"
	header.TextColor3 = Color3.fromRGB(255, 255, 255)
	header.TextSize = TEXT_SIZE
	header.TextTruncate = Enum.TextTruncate.None
	header.TextWrapped = false
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.AutomaticSize = Enum.AutomaticSize.X
	header.BackgroundTransparency = 1
	header.LayoutOrder = 1
	header.Size = UDim2.fromOffset(0, 16)
	header.ZIndex = 18
	header.Parent = box

	local layout = Instance.new("UIListLayout")
	layout.Name = "Layout"
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = box

	local UICorner = Instance.new("UICorner")
	UICorner.Name = "CaptionCorner"
	UICorner.Parent = box

	local padding = Instance.new("UIPadding")
	padding.Name = "Padding"
	padding.PaddingBottom = UDim.new(0, 12)
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingRight = UDim.new(0, 12)
	padding.PaddingTop = UDim.new(0, 12)
	padding.Parent = box

	local hotkeys = Instance.new("Frame")
	hotkeys.Name = "Hotkeys"
	hotkeys.AutomaticSize = Enum.AutomaticSize.Y
	hotkeys.BackgroundTransparency = 1
	hotkeys.LayoutOrder = 3
	hotkeys.Size = UDim2.fromScale(1, 0)
	hotkeys.Visible = false
	hotkeys.Parent = box

	local layout1 = Instance.new("UIListLayout")
	layout1.Name = "Layout1"
	layout1.Padding = UDim.new(0, 6)
	layout1.FillDirection = Enum.FillDirection.Vertical
	layout1.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout1.HorizontalFlex = Enum.UIFlexAlignment.None
	layout1.ItemLineAlignment = Enum.ItemLineAlignment.Automatic
	layout1.VerticalFlex = Enum.UIFlexAlignment.None
	layout1.SortOrder = Enum.SortOrder.LayoutOrder
	layout1.Parent = hotkeys

	local keyTag1 = Instance.new("ImageLabel")
	keyTag1.Name = "Key1"
	keyTag1.Image = "rbxasset://textures/ui/Controls/key_single.png"
	keyTag1.ImageTransparency = 0.7
	keyTag1.ScaleType = Enum.ScaleType.Slice
	keyTag1.SliceCenter = Rect.new(5, 5, 23, 24)
	keyTag1.AutomaticSize = Enum.AutomaticSize.X
	keyTag1.BackgroundTransparency = 1
	keyTag1.LayoutOrder = 1
	keyTag1.Size = UDim2.fromOffset(0, 30)
	keyTag1.ZIndex = 15
	keyTag1.Parent = hotkeys

	local inset = Instance.new("UIPadding")
	inset.Name = "Inset"
	inset.PaddingLeft = UDim.new(0, 8)
	inset.PaddingRight = UDim.new(0, 8)
	inset.Parent = keyTag1

	local labelContent = Instance.new("TextLabel")
	labelContent.AutoLocalize = false
	labelContent.Name = "LabelContent"
	labelContent.FontFace = Font.new(
		"rbxasset://fonts/families/GothamSSm.json",
		Enum.FontWeight.Medium,
		Enum.FontStyle.Normal
	)
	labelContent.Text = ""
	labelContent.TextColor3 = Color3.fromRGB(189, 190, 190)
	labelContent.TextSize = TEXT_SIZE
	labelContent.AutomaticSize = Enum.AutomaticSize.X
	labelContent.BackgroundTransparency = 1
	labelContent.Position = UDim2.fromOffset(0, -1)
	labelContent.Size = UDim2.fromScale(1, 1)
	labelContent.ZIndex = 16
	labelContent.Parent = keyTag1
	
	local caret = Instance.new("ImageLabel")
	caret.Name = "Caret"
	caret.Image = "rbxassetid://101906294438076"
	caret.ImageColor3 = CAPTION_COLOR
	caret.AnchorPoint = Vector2.new(0, 0.5)
	caret.BackgroundTransparency = 1
	caret.Position = UDim2.new(0, 0, 0, 4)
	caret.Size = UDim2.fromOffset(16, 8)
	caret.ZIndex = 12
	caret.Parent = caption

	local dropShadow = Instance.new("ImageLabel")
	dropShadow.Visible = true
	dropShadow.Name = "DropShadow"
	dropShadow.Image = "rbxassetid://124920646932671"
	dropShadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
	dropShadow.ImageTransparency = 0.45
	dropShadow.ScaleType = Enum.ScaleType.Slice
	dropShadow.SliceCenter = Rect.new(12, 12, 13, 13)
	dropShadow.BackgroundTransparency = 1
	dropShadow.Position = UDim2.fromOffset(0, 5)
	dropShadow.Size = UDim2.new(1, 0, 0, 48)
	dropShadow.Parent = caption
	__hubConnect(box:GetPropertyChangedSignal("AbsoluteSize"), function()
		dropShadow.Size = UDim2.new(1, 0, 0, box.AbsoluteSize.Y + 8)
	end)
	
	 
	 
	 
	local captionJanitor = icon.captionJanitor
	local _, captionClone = icon:clipOutside(caption)
	captionClone.AutomaticSize = Enum.AutomaticSize.None
	local function matchSize()
		local absolute = caption.AbsoluteSize
		captionClone.Size = UDim2.fromOffset(absolute.X, absolute.Y)
	end
	captionJanitor:add(__hubConnect(caption:GetPropertyChangedSignal("AbsoluteSize"), matchSize))
	matchSize()
	
	
	
	 
	local isCompletelyEnabled = false
	local captionHeader = caption.Box.Header
	local UserInputService = game:GetService("UserInputService")
	local function updateHotkey(keyCodeEnum)
		local hasKeyboard = UserInputService.KeyboardEnabled
		local text = caption:GetAttribute("CaptionText") or ""
		local hideHeader = text == "_hotkey_"
		if not hasKeyboard and hideHeader then
			icon:setCaption()
			return
		end
		captionHeader.Text = text
		captionHeader.Visible = not hideHeader
		if keyCodeEnum then
			labelContent.Text = keyCodeEnum.Name
			hotkeys.Visible = true
		end
		if not hasKeyboard then
			hotkeys.Visible = false
		end
	end
	__hubConnect(caption:GetAttributeChangedSignal("CaptionText"), updateHotkey)

	local EASING_STYLE = Enum.EasingStyle.Quad
	local TWEEN_SPEED = 0.2
	local TWEEN_INFO_IN = TweenInfo.new(TWEEN_SPEED, EASING_STYLE, Enum.EasingDirection.In)
	local TWEEN_INFO_OUT = TweenInfo.new(TWEEN_SPEED, EASING_STYLE, Enum.EasingDirection.Out)
	local TweenService = game:GetService("TweenService")
	local RunService = game:GetService("RunService")
	local function getCaptionPosition(customEnabled)
		local enabled = if customEnabled ~= nil then customEnabled else isCompletelyEnabled
		local yOut = 2
		local yIn = yOut + 8
		local yOffset = if enabled then yIn else yOut
		return UDim2.new(0.5, 0, 1, yOffset)
	end
	local function updatePosition(forcedEnabled)
		
		 
		if not isCompletelyEnabled then
			return
		end
		
		 
		 
		 
		local enabled = if forcedEnabled ~= nil then forcedEnabled else isCompletelyEnabled
		local startPosition = getCaptionPosition(not enabled)
		local endPosition = getCaptionPosition(enabled)
		
		 
		 
		if enabled then
			local caretY = caret.Position.Y.Offset
			caret.Position = UDim2.fromOffset(0, caretY)
			caption.AutomaticSize = Enum.AutomaticSize.XY
			caption.Size = UDim2.fromOffset(32, 53)
		else
			local absolute = caption.AbsoluteSize
			caption.AutomaticSize = Enum.AutomaticSize.Y
			caption.Size = UDim2.fromOffset(absolute.X, absolute.Y)
		end
		
		 
		local previousCaretX
		local function updateCaret()
			local caretX = clickRegion.AbsolutePosition.X - caption.AbsolutePosition.X + clickRegion.AbsoluteSize.X/2 - caret.AbsoluteSize.X/2
			local caretY = caret.Position.Y.Offset
			local newCaretPosition = UDim2.fromOffset(caretX, caretY)
			if previousCaretX ~= caretX then
				 
				 
				 
				 
				previousCaretX = caretX
				caret.Position = UDim2.fromOffset(0, caretY)
				task.wait()
			end
			caret.Position = newCaretPosition
		end
		captionClone.Position = startPosition
		updateCaret()
		
		 
		local tweenInfo = (enabled and TWEEN_INFO_IN) or TWEEN_INFO_OUT
		local tween = TweenService:Create(captionClone, tweenInfo, {Position = endPosition})
		local updateCaretConnection = __hubConnect(RunService.Heartbeat, updateCaret)
		tween:Play()
		tween.Completed:Once(function()
			updateCaretConnection:Disconnect()
		end)
		
	end
	captionJanitor:add(__hubConnect(clickRegion:GetPropertyChangedSignal("AbsoluteSize"), function()
		updatePosition()
	end))
	updatePosition(false)
	
	captionJanitor:add(__hubConnect(icon.toggleKeyAdded, updateHotkey))
	for keyCodeEnum, _ in pairs(icon.bindedToggleKeys) do
		updateHotkey(keyCodeEnum)
		break
	end
	captionJanitor:add(__hubConnect(icon.fakeToggleKeyChanged, updateHotkey))
	local fakeToggleKey = icon.fakeToggleKey
	if fakeToggleKey then
		updateHotkey(fakeToggleKey)
	end

	local function setCaptionEnabled(enabled)
		if isCompletelyEnabled == enabled then
			return
		end
		local joinedFrame = icon.joinedFrame
		if joinedFrame and string.match(joinedFrame.Name, "Dropdown") then
			enabled = false
		end
		isCompletelyEnabled = enabled
		local newTransparency = (enabled and 0) or 1
		local tweenInfo = (enabled and TWEEN_INFO_IN) or TWEEN_INFO_OUT
		local tweenTransparency = TweenService:Create(caption, tweenInfo, {
			GroupTransparency = newTransparency
		})
		tweenTransparency:Play()
		if enabled then
			captionClone:SetAttribute("ForceUpdate", true)
		end
		updatePosition()
		updateHotkey()
	end
	
	local WAIT_DURATION = 0.5
	local RECOVER_PERIOD = 0.3
	local Icon = icon._iconRef
	captionJanitor:add(__hubConnect(icon.stateChanged, function(stateName)
		if stateName == "Viewing" then
			local lastClock = Icon.captionLastClosedClock
			local clockDifference = (lastClock and os.clock() - lastClock) or 999
			local waitDuration = (clockDifference < RECOVER_PERIOD and 0) or WAIT_DURATION
			__hubDelay(waitDuration, function()
				if icon.activeState == "Viewing" then
					setCaptionEnabled(true)
				end
			end)
		else
			Icon.captionLastClosedClock = os.clock()
			setCaptionEnabled(false)
		end
	end))
	
	return caption
end
end

__BUNDLED_MODULES["Elements/Dropdown"] = function()
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Themes = __BUNDLED_MODULES["Features/Themes"]()
local PADDING = 0  
return function(icon)
	
	local dropdown = Instance.new("Frame")  
	dropdown.Name = "Dropdown"
	dropdown.AutomaticSize = Enum.AutomaticSize.X
	dropdown.BackgroundTransparency = 1
	dropdown.BorderSizePixel = 0
	dropdown.AnchorPoint = Vector2.new(0.5, 0)
	dropdown.Position = UDim2.new(0.5, 0, 1, 10)
	dropdown.ZIndex = -2
	dropdown.ClipsDescendants = true
	dropdown.Parent = icon.widget

	 
	local GuiService = game:GetService("GuiService")
	icon:setBehaviour("Dropdown", "BackgroundTransparency", function(value)
		local preference = GuiService.PreferredTransparency
		local newValue = value * preference
		if value == 1 then
			return value
		end
		return newValue
	end)
	icon.janitor:add(__hubConnect(GuiService:GetPropertyChangedSignal("PreferredTransparency"), function()
		icon:refreshAppearance(dropdown, "BackgroundTransparency")
	end))

	local UICorner = Instance.new("UICorner")
	UICorner.Name = "DropdownCorner"
	UICorner.CornerRadius = UDim.new(0, 10)
	UICorner.Parent = dropdown

	local dropdownScroller = Instance.new("ScrollingFrame")
	dropdownScroller.Name = "DropdownScroller"
	dropdownScroller.AutomaticSize = Enum.AutomaticSize.X
	dropdownScroller.BackgroundTransparency = 1
	dropdownScroller.BorderSizePixel = 0
	dropdownScroller.AnchorPoint = Vector2.new(0, 0)
	dropdownScroller.Position = UDim2.new(0, 0, 0, 0)
	dropdownScroller.ZIndex = -1
	dropdownScroller.ClipsDescendants = true
	dropdownScroller.Visible = true
	dropdownScroller.VerticalScrollBarInset = Enum.ScrollBarInset.None  
	dropdownScroller.VerticalScrollBarPosition = Enum.VerticalScrollBarPosition.Right
	dropdownScroller.Active = false
	dropdownScroller.ScrollingEnabled = true
	dropdownScroller.AutomaticCanvasSize = Enum.AutomaticSize.Y
	dropdownScroller.ScrollBarThickness = 5
	dropdownScroller.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
	dropdownScroller.ScrollBarImageTransparency = 0.8
	dropdownScroller.CanvasSize = UDim2.new(0, 0, 0, 0)
	dropdownScroller.Selectable = false
	dropdownScroller.Active = true
	dropdownScroller.Parent = dropdown

	local TweenDuration = Instance.new("NumberValue")  
	TweenDuration.Name = "DropdownSpeed"
	TweenDuration.Value = 0.07
	TweenDuration.Parent = dropdown

	local dropdownPadding = Instance.new("UIPadding")
	dropdownPadding.Name = "DropdownPadding"
	dropdownPadding.PaddingTop = UDim.new(0, PADDING)
	dropdownPadding.PaddingBottom = UDim.new(0, PADDING)
	dropdownPadding.Parent = dropdownScroller

	local dropdownList = Instance.new("UIListLayout")
	dropdownList.Name = "DropdownList"
	dropdownList.FillDirection = Enum.FillDirection.Vertical
	dropdownList.SortOrder = Enum.SortOrder.LayoutOrder
	dropdownList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	dropdownList.HorizontalFlex = Enum.UIFlexAlignment.SpaceEvenly
	dropdownList.Parent = dropdownScroller

	local dropdownJanitor = icon.dropdownJanitor
	local Icon = icon._iconRef
	__hubConnect(icon.dropdownChildAdded, function(childIcon)
		local _, modificationUID = childIcon:modifyTheme({
			{"Widget", "BorderSize", 0},
			{"IconCorners", "CornerRadius", UDim.new(0, 10)},
			{"Widget", "MinimumWidth", 190},
			{"Widget", "MinimumHeight", 58},
			{"IconLabel", "TextSize", 20},
			{"IconOverlay", "Size", UDim2.new(1, 0, 1, 0)},
			{"PaddingLeft", "Size", UDim2.fromOffset(25, 0)},
			{"Notice", "Position", UDim2.new(1, -24, 0, 5)},
			{"ContentsList", "HorizontalAlignment", Enum.HorizontalAlignment.Left},
			{"Selection", "Size", UDim2.new(1, -PADDING, 1, -PADDING)},
			{"Selection", "Position", UDim2.new(0, PADDING/2, 0, PADDING/2)},
		})
		__hubDefer(function()
			childIcon.joinJanitor:add(function()
				childIcon:removeModification(modificationUID)
			end)
		end)
	end)
	__hubConnect(icon.dropdownSet, function(arrayOfIcons)
		for i, otherIconUID in pairs(icon.dropdownIcons) do
			local otherIcon = Icon.getIconByUID(otherIconUID)
			otherIcon:destroy()
		end
		if type(arrayOfIcons) == "table" then
			for i, otherIcon in pairs(arrayOfIcons) do
				otherIcon:joinDropdown(icon)
			end
		end
	end)

	local function updateMaxIcons()
		 
		local maxIcons = dropdown:GetAttribute("MaxIcons")
		if not maxIcons then return 0 end
		local children = {}
		for _, child in pairs(dropdownScroller:GetChildren()) do
			if child:IsA("GuiObject") and child.Visible then
				table.insert(children, child)
			end
		end

		table.sort(children, function(a, b) return a.AbsolutePosition.Y < b.AbsolutePosition.Y end)
		local totalHeight = 0
		local maxIconsRoundedUp = math.ceil(maxIcons)
		for i = 1, maxIconsRoundedUp do
			local child = children[i]
			if not child then break end
			local height = child.AbsoluteSize.Y
			local isReduced = i == maxIconsRoundedUp and maxIconsRoundedUp ~= maxIcons
			if isReduced then
				height *= (maxIcons - maxIconsRoundedUp + 1)
			end
			totalHeight += height
		end
		totalHeight += dropdownPadding.PaddingTop.Offset + dropdownPadding.PaddingBottom.Offset
		return totalHeight
	end
	
	local openTween = nil
	local closeTween = nil
	local currentSpeedMultiplier = nil
	local currentTweenInfo = nil
	local function getTweenInfo()
		local speedMultiplier = Themes.getInstanceValue(dropdown, "MaxIcons") or 1
		if currentSpeedMultiplier and currentSpeedMultiplier == speedMultiplier and currentTweenInfo then
			return currentTweenInfo
		end
		local newTweenInfo = TweenInfo.new(
			TweenDuration.Value * speedMultiplier,
			Enum.EasingStyle.Exponential,
			Enum.EasingDirection.Out
		)
		currentTweenInfo = newTweenInfo
		currentSpeedMultiplier = speedMultiplier
		return newTweenInfo
	end
	local function updateVisibility()
		 
		local tweenInfo = getTweenInfo()
		
		if openTween then
			openTween:Cancel()
			openTween = nil
		end
		if closeTween then
			closeTween:Cancel()
			closeTween = nil
		end

		if icon.isSelected then
			local height = updateMaxIcons()
			dropdown.Visible = true
			dropdown.BackgroundTransparency = 0  
			dropdown.Size = UDim2.new(0, dropdown.Size.X.Offset, 0, 0)  

			openTween = TweenService:Create(dropdown, tweenInfo, {Size = UDim2.new(0, dropdown.Size.X.Offset, 0, height)})
			openTween:Play()
			__hubConnect(openTween.Completed, function()
				openTween = nil
			end)
		else
			local closeTweenInfo = TweenInfo.new(0)
			closeTween = TweenService:Create(dropdown, closeTweenInfo, {Size = UDim2.new(0, dropdown.Size.X.Offset, 0, 0)})
			closeTween:Play()
			__hubConnect(closeTween.Completed, function()
				closeTween = nil
			end)
		end
	end

	dropdownJanitor:add(__hubConnect(icon.toggled, updateVisibility))
	updateVisibility()
	 

	local function updateChildSize()
		local tweenInfo = getTweenInfo()
		if not icon.isSelected then return end
		if openTween then
			openTween:Cancel()
			openTween = nil
		end
		if closeTween then
			closeTween:Cancel()
			closeTween = nil
		end
		
		RunService.Heartbeat:Wait()
		
		local height = updateMaxIcons()

		openTween = TweenService:Create(dropdown, tweenInfo, {Size = UDim2.new(0, dropdown.Size.X.Offset, 0, height)})
		openTween:Play()
		__hubConnect(openTween.Completed, function()	
			openTween = nil
		end)
	end

	dropdownJanitor:add(__hubConnect(icon.toggled, updateVisibility))

	 
	local updateCount = 0
	local isUpdating = false

	 
	 
	local function updateMaxIconsListener()
		updateCount += 1
		if isUpdating then return end
		local myUpdateCount = updateCount
		isUpdating = true
		__hubDefer(function()
			isUpdating = false
			if updateCount ~= myUpdateCount then
				updateMaxIconsListener()
			end
		end)
		local maxIcons = dropdown:GetAttribute("MaxIcons")
		if not maxIcons then return end

		local orderedInstances = {}
		for _, child in pairs(dropdownScroller:GetChildren()) do
			if child:IsA("GuiObject") and child.Visible then
				table.insert(orderedInstances, {child, child.AbsolutePosition.Y})
			end
		end
		table.sort(orderedInstances, function(a, b) return a[2] < b[2] end)

		local totalHeight = 0
		local hasSetNextSelection = false
		local maxIconsRoundedUp = math.ceil(maxIcons)
		for i = 1, maxIconsRoundedUp do
			local group = orderedInstances[i]
			if not group then break end
			local child = group[1]
			local height = child.AbsoluteSize.Y
			local isReduced = i == maxIconsRoundedUp and maxIconsRoundedUp ~= maxIcons
			if isReduced then
				height = height * (maxIcons - maxIconsRoundedUp + 1)
			end
			totalHeight += height
			if isReduced then
				continue
			end
			local iconUID = child:GetAttribute("WidgetUID")
			local childIcon = iconUID and Icon.getIconByUID(iconUID)
			if childIcon then
				local nextSelection = nil
				if not hasSetNextSelection then
					hasSetNextSelection = true
					nextSelection = icon:getInstance("ClickRegion")
				end
				childIcon:getInstance("ClickRegion").NextSelectionUp = nextSelection
			end
		end
		totalHeight += dropdownPadding.PaddingTop.Offset + dropdownPadding.PaddingBottom.Offset

		dropdownScroller.Size = UDim2.fromOffset(0, totalHeight)

	end

	dropdownJanitor:add(__hubConnect(dropdownScroller:GetPropertyChangedSignal("AbsoluteCanvasSize"), updateMaxIconsListener))
	dropdownJanitor:add(__hubConnect(dropdownScroller.ChildAdded, updateMaxIconsListener))
	dropdownJanitor:add(__hubConnect(dropdownScroller.ChildRemoved, updateChildSize))  
	dropdownJanitor:add(__hubConnect(dropdownScroller.ChildRemoved, updateMaxIconsListener))
	dropdownJanitor:add(__hubConnect(dropdown:GetAttributeChangedSignal("MaxIcons"), updateMaxIconsListener))
	dropdownJanitor:add(__hubConnect(dropdown:GetAttributeChangedSignal("MaxIcons"), updateChildSize))
	dropdownJanitor:add(__hubConnect(icon.childThemeModified, updateMaxIconsListener))
	updateMaxIconsListener()

	 
	local function connectVisibilityListeners(child)
		if child:IsA("GuiObject") then
			__hubConnect(child:GetPropertyChangedSignal("Visible"), updateChildSize)
			__hubConnect(child:GetPropertyChangedSignal("Size"), updateChildSize)  
		end
	end
	
	 
	for _, child in pairs(dropdownScroller:GetChildren()) do
		connectVisibilityListeners(child)
	end
	 
	__hubConnect(dropdownScroller.ChildAdded, function(child)
		RunService.Heartbeat:Wait()
		connectVisibilityListeners(child)
		updateChildSize()
	end)

	 
	dropdown.Visible = false

	return dropdown
end
end

__BUNDLED_MODULES["Elements/Indicator"] = function()
return function(icon, Icon)

	local widget = icon.widget
	local contents = icon:getInstance("Contents")
	local indicator = Instance.new("Frame")
	indicator.Name = "Indicator"
	indicator.LayoutOrder = 9999999
	indicator.ZIndex = 6
	indicator.Size = UDim2.new(0, 42, 0, 42)
	indicator.BorderColor3 = Color3.fromRGB(0, 0, 0)
	indicator.BackgroundTransparency = 1
	indicator.Position = UDim2.new(1, 0, 0.5, 0)
	indicator.BorderSizePixel = 0
	indicator.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	indicator.Parent = contents

	local indicatorButton = Instance.new("Frame")
	indicatorButton.Name = "IndicatorButton"
	indicatorButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
	indicatorButton.AnchorPoint = Vector2.new(0.5, 0.5)
	indicatorButton.BorderSizePixel = 0
	indicatorButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	indicatorButton.Parent = indicator
	
	local GuiService = game:GetService("GuiService")
	local GamepadService = game:GetService("GamepadService")
	local ourClickRegion = icon:getInstance("ClickRegion")
	local function selectionChanged()
		local selectedClickRegion = GuiService.SelectedObject
		if selectedClickRegion == ourClickRegion then
			indicatorButton.BackgroundTransparency = 1
			indicatorButton.Position = UDim2.new(0.5, -2, 0.5, 0)
			indicatorButton.Size = UDim2.fromScale(1.2, 1.2)
		else
			indicatorButton.BackgroundTransparency = 0.75
			indicatorButton.Position = UDim2.new(0.5, 2, 0.5, 0)
			indicatorButton.Size = UDim2.fromScale(1, 1)
		end
	end
	icon.janitor:add(__hubConnect(GuiService:GetPropertyChangedSignal("SelectedObject"), selectionChanged))
	selectionChanged()

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.LayoutOrder = 2
	imageLabel.ZIndex = 15
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Size = UDim2.new(0.5, 0, 0.5, 0)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
	imageLabel.Image = "rbxasset://textures/ui/Controls/XboxController/DPadUp@2x.png"
	imageLabel.Parent = indicatorButton

	local UICorner = Instance.new("UICorner")
	UICorner.CornerRadius = UDim.new(1, 0)
	UICorner.Parent = indicatorButton

	local UserInputService = game:GetService("UserInputService")
	local function setIndicatorVisible(visibility)
		if visibility == nil then
			visibility = indicator.Visible
		end
		if GamepadService.GamepadCursorEnabled then
			visibility = false
		end
		if visibility then
			icon:modifyTheme({"PaddingRight", "Size", UDim2.new(0, 0, 1, 0)}, "IndicatorPadding")
		elseif indicator.Visible then
			icon:removeModification("IndicatorPadding")
		end
		icon:modifyTheme({"Indicator", "Visible", visibility})
		icon.updateSize:Fire()
	end
	icon.janitor:add(__hubConnect(GamepadService:GetPropertyChangedSignal("GamepadCursorEnabled"), setIndicatorVisible))
	__hubConnect(icon.indicatorSet, function(keyCode)
		local visibility = false
		if keyCode then
			imageLabel.Image = UserInputService:GetImageForKeyCode(keyCode)
			visibility = true
		end
		setIndicatorVisible(visibility)
	end)

	local function updateSize()
		local ySize = widget.AbsoluteSize.Y*0.96
		indicator.Size = UDim2.new(0, ySize, 0, ySize)
	end
	__hubConnect(widget:GetPropertyChangedSignal("AbsoluteSize"), updateSize)
	updateSize()

	return indicator
end
end

__BUNDLED_MODULES["main"] = function()
 
 



































 
local Signal = __BUNDLED_MODULES["Packages/GoodSignal"]()
local Janitor = __BUNDLED_MODULES["Packages/Janitor"]()
local Utility = __BUNDLED_MODULES["Utility"]()
local Themes = __BUNDLED_MODULES["Features/Themes"]()
local Gamepad = __BUNDLED_MODULES["Features/Gamepad"]()
local Overflow = __BUNDLED_MODULES["Features/Overflow"]()
local Icon = {}
Icon.__index = Icon

 
local UserInputService = Utility.Clone(game:GetService("UserInputService"))
local ContentProvider = Utility.Clone(game:GetService("ContentProvider"))
local StarterGui = Utility.Clone(game:GetService("StarterGui"))
local Types = __BUNDLED_MODULES["Types"]()

 
export type Icon = Types.Icon



 
local iconsDict = {}
local anyIconSelected = Signal.new()
local totalCreatedIcons = 0
local preferredInput = {
	mobile = Enum.PreferredInput.Touch,
	desktop = Enum.PreferredInput.KeyboardAndMouse,
	console = Enum.PreferredInput.Gamepad
}



 
Icon.baseDisplayOrderChanged = Signal.new()
Icon.baseDisplayOrder = 10
Icon.baseTheme = __BUNDLED_MODULES["Features/Themes/Default"]()
Icon.isOldTopbar = false  
Icon.iconsDictionary = iconsDict
Icon.insetHeightChanged = Signal.new()
Icon.container = __BUNDLED_MODULES["Elements/Container"]()(Icon)
 
 
 
Icon.topbarHoldersOverride = nil
Icon.topbarPrimaryScreenGuiOverride = nil
Icon.topbarEnabled = true
Icon.iconAdded = Signal.new()
Icon.iconRemoved = Signal.new()
Icon.iconChanged = Signal.new()



 
function Icon.getIcons()
	return Icon.iconsDictionary
end

function Icon.getIconByUID(UID)
	local match = Icon.iconsDictionary[UID]
	if match then
		return match
	end
	return nil
end

function Icon.getIcon(nameOrUID)
	local match = Icon.getIconByUID(nameOrUID)
	if match then
		return match
	end
	for _, icon in pairs(iconsDict) do
		if icon.name == nameOrUID then
			return icon
		end
	end
	return nil
end


function Icon.setTopbarEnabled(bool, isInternal)
	if typeof(bool) ~= "boolean" then
		bool = Icon.topbarEnabled
	end
	if not isInternal then
		Icon.topbarEnabled = bool
	end
	for _, screenGui in pairs(Icon.container) do
		screenGui.Enabled = bool
	end
end

function Icon.modifyBaseTheme(modifications)
	modifications = Themes.getModifications(modifications)
	for _, modification in pairs(modifications) do
		for _, detail in pairs(Icon.baseTheme) do
			Themes.merge(detail, modification)
		end
	end
	for _, icon in pairs(iconsDict) do
		icon:setTheme(Icon.baseTheme)
	end
end

function Icon.setDisplayOrder(int)
	Icon.baseDisplayOrder = int
	Icon.baseDisplayOrderChanged:Fire(int)
end



 
__hubDefer(function()
    for _, screenGui in pairs(Icon.container) do
        Utility.ProtectUI(screenGui)
    end
    __BUNDLED_MODULES["Attribute"]()
end)
__hubDefer(Overflow.start, Icon)



 
function Icon.new()
	local self = {}
	setmetatable(self, Icon)

	 
	local janitor = Janitor.new()
	self.janitor = janitor
	self.themesJanitor = janitor:add(Janitor.new())
	self.singleClickJanitor = janitor:add(Janitor.new())
	self.captionJanitor = janitor:add(Janitor.new())
	self.joinJanitor = janitor:add(Janitor.new())
	self.menuJanitor = janitor:add(Janitor.new())
	self.dropdownJanitor = janitor:add(Janitor.new())

	 
	local iconUID = Utility.generateUID()
	iconsDict[iconUID] = self
	janitor:add(function()
		iconsDict[iconUID] = nil
	end)

	 
	self.selected = janitor:add(Signal.new())
	self.deselected = janitor:add(Signal.new())
	self.toggled = janitor:add(Signal.new())
	self.viewingStarted = janitor:add(Signal.new())
	self.viewingEnded = janitor:add(Signal.new())
	self.stateChanged = janitor:add(Signal.new())
	self.notified = janitor:add(Signal.new())
	self.noticeStarted = janitor:add(Signal.new())
	self.noticeChanged = janitor:add(Signal.new())
	self.endNotices = janitor:add(Signal.new())
	self.toggleKeyAdded = janitor:add(Signal.new())
	self.fakeToggleKeyChanged = janitor:add(Signal.new())
	self.alignmentChanged = janitor:add(Signal.new())
	self.updateSize = janitor:add(Signal.new())
	self.resizingComplete = janitor:add(Signal.new())
	self.joinedParent = janitor:add(Signal.new())
	self.menuSet = janitor:add(Signal.new())
	self.dropdownSet = janitor:add(Signal.new())
	self.updateMenu = janitor:add(Signal.new())
	self.startMenuUpdate = janitor:add(Signal.new())
	self.childThemeModified = janitor:add(Signal.new())
	self.indicatorSet = janitor:add(Signal.new())
	self.dropdownChildAdded = janitor:add(Signal.new())
	self.menuChildAdded = janitor:add(Signal.new())

	 
	self._iconRef = Icon
	self.UID = iconUID
	self.isEnabled = true
	self.enabled = self.isEnabled  
	self.isSelected = false
	self.isViewing = false
	self.joinedFrame = false
	self.parentIconUID = false
	self.deselectWhenOtherIconSelected = true
	self.totalNotices = 0
	self.activeState = "Deselected"
	self.alignment = ""
	self.originalAlignment = ""
	self.appliedTheme = {}
	self.appearance = {}
	self.cachedInstances = {}
	self.cachedNamesToInstances = {}
	self.cachedCollectives = {}
	self.bindedToggleKeys = {}
	self.customBehaviours = {}
	self.toggleItems = {}
	self.bindedEvents = {}
	self.notices = {}
	self.menuIcons = {}
	self.dropdownIcons = {}
	self.childIconsDict = {}
	self.creationTime = os.clock()

	 
	local widget = janitor:add(__BUNDLED_MODULES["Elements/Widget"]()(self, Icon))
	self.widget = widget
	self:setAlignment()
	
	 
	 
	totalCreatedIcons += 1
	local ourOrder = 1+(totalCreatedIcons*0.01)
	self:setOrder(ourOrder, "deselected")
	self:setOrder(ourOrder, "selected")

	 
	self:setTheme(Icon.baseTheme)

	 
	local clickRegion = self:getInstance("ClickRegion")
	local hasUsedMouseButton1Click = false
	local lastToggleTime = 0
	local DEBOUNCE_TIME = 0.1  

	local function handleToggle()
		if self.locked then
			return
		end

		 
		local currentTime = tick()
		if currentTime - lastToggleTime < DEBOUNCE_TIME then
			return
		end
		lastToggleTime = currentTime

		if self.isSelected then
			self:deselect("User", self)
		else
			self:select("User", self)
		end
	end

	__hubConnect(clickRegion.MouseButton1Click, function()
		hasUsedMouseButton1Click = true
		handleToggle()
	end)

	__hubConnect(clickRegion.TouchTap, function()
		 
		 
		 
		 
		 
		 
		if not hasUsedMouseButton1Click then
			handleToggle()
		end
	end)

	 
	janitor:add(__hubConnect(UserInputService.InputBegan, function(input, touchingAnObject)
		if self.locked then
			return
		end
		if self.bindedToggleKeys[input.KeyCode] and not touchingAnObject then
			handleToggle()
		end
	end))

	 
	 
	 
	local function viewingStarted(dontSetState)
		if self.locked then
			return
		end
		self.isViewing = true
		self.viewingStarted:Fire(true)
		if not dontSetState then
			self:setState("Viewing", "User", self)
		end
	end
	local function viewingEnded()
		if self.locked then
			return
		end
		self.isViewing = false
		self.viewingEnded:Fire(true)
		self:setState(nil, "User", self)
	end
	__hubConnect(self.joinedParent, function()
		if self.isViewing then
			viewingEnded()
		end
	end)
	__hubConnect(clickRegion.MouseEnter, function()
		local dontSetState = UserInputService.PreferredInput ~= preferredInput.desktop
		viewingStarted(dontSetState)
	end)
	local touchCount = 0
	janitor:add(__hubConnect(UserInputService.TouchEnded, viewingEnded))
	__hubConnect(clickRegion.MouseLeave, viewingEnded)
	__hubConnect(clickRegion.SelectionGained, viewingStarted)
	__hubConnect(clickRegion.SelectionLost, viewingEnded)
	__hubConnect(clickRegion.MouseButton1Down, function()
		if not self.locked and UserInputService.PreferredInput == preferredInput.mobile then
			touchCount += 1
			local myTouchCount = touchCount
			__hubDelay(0.2, function()
				if myTouchCount == touchCount then
					viewingStarted()
				end
			end)
		end
	end)
	__hubConnect(clickRegion.MouseButton1Up, function()
		touchCount += 1
	end)

	 
	local iconOverlay = self:getInstance("IconOverlay")
	__hubConnect(self.viewingStarted, function()
		iconOverlay.Visible = not self.overlayDisabled
	end)
	__hubConnect(self.viewingEnded, function()
		iconOverlay.Visible = false
	end)

	 
	janitor:add(__hubConnect(anyIconSelected, function(incomingIcon)
		if incomingIcon ~= self and self.deselectWhenOtherIconSelected and incomingIcon.deselectWhenOtherIconSelected then
			self:deselect("AutoDeselect", incomingIcon)
		end
	end))

	 
	 
	 
	 
	 
	local source =  debug.info(2, "s")
	local sourcePath = string.split(source, ".")
	local origin = game
	local originsScreenGui
	for i, sourceName in pairs(sourcePath) do
		origin = origin:FindFirstChild(sourceName)
		if not origin then
			break
		end
		if origin:IsA("ScreenGui") then
			originsScreenGui = origin
		end
	end
	if origin and originsScreenGui and originsScreenGui.ResetOnSpawn == true then
		self.originsScreenGui = originsScreenGui
		Utility.localPlayerRespawned(function()
			self:destroy()
		end)
	end

	 
	__hubConnect(self.toggled, function(isSelected)
		self.noticeChanged:Fire(self.totalNotices)
		for childIconUID, _ in pairs(self.childIconsDict) do
			local childIcon = Icon.getIconByUID(childIconUID)
			childIcon.noticeChanged:Fire(childIcon.totalNotices)
			if not isSelected and childIcon.isSelected then
				 
				 
				for _, _ in pairs(childIcon.childIconsDict) do
					childIcon:deselect("HideParentFeature", self)
				end
			end
		end
	end)
	
	 
	 
	 
	 
	 
	 
	 
	 
	__hubConnect(self.selected, function()
		local isDropdown = #self.dropdownIcons > 0
		if isDropdown then
			if StarterGui:GetCore("ChatActive") and self.alignment ~= "Right" then
				self.chatWasPreviouslyActive = true
				StarterGui:SetCore("ChatActive", false)
			end
			if StarterGui:GetCoreGuiEnabled("PlayerList") and self.alignment ~= "Left" then
				self.playerlistWasPreviouslyActive = true
				StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
			end
		end
	end)
	__hubConnect(self.deselected, function()
		if self.chatWasPreviouslyActive then
			self.chatWasPreviouslyActive = nil
			StarterGui:SetCore("ChatActive", true)
		end
		if self.playerlistWasPreviouslyActive then
			self.playerlistWasPreviouslyActive = nil
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true)
		end
	end)
	
	 
	 
	 
	__hubDelay(0.1, function()
		if self.activeState == "Deselected" then
			self.stateChanged:Fire("Deselected")
			self:refresh()
		end
	end)
	
	 
	Icon.iconAdded:Fire(self)

	return self
end



 
function Icon:setName(name)
	self.widget.Name = name
	self.name = name
	return self
end

function Icon:setState(incomingStateName, fromSource, sourceIcon)
	 
	 
	 
	if not incomingStateName then
		incomingStateName = (self.isSelected and "Selected") or "Deselected"
	end
	local stateName = Utility.formatStateName(incomingStateName)
	local previousStateName = self.activeState
	if previousStateName == stateName then
		return
	end
	local currentIsSelected = self.isSelected
	self.activeState = stateName
	if stateName == "Deselected" then
		self.isSelected = false
		if currentIsSelected then
			self.toggled:Fire(false, fromSource, sourceIcon)
			self.deselected:Fire(fromSource, sourceIcon)
		end
		self:_setToggleItemsVisible(false, fromSource, sourceIcon)
	elseif stateName == "Selected" then
		self.isSelected = true
		if not currentIsSelected then
			self.toggled:Fire(true, fromSource, sourceIcon)
			self.selected:Fire(fromSource, sourceIcon)
			anyIconSelected:Fire(self, fromSource, sourceIcon)
		end
		self:_setToggleItemsVisible(true, fromSource, sourceIcon)
	end
	self.stateChanged:Fire(stateName, fromSource, sourceIcon)
end

function Icon:getInstance(name)
	 
	 
	 
	local instance = self.cachedNamesToInstances[name]
	if instance then
		return instance
	end
	local function cacheInstance(childName, child)
		local currentCache = self.cachedInstances[child]
		if not currentCache then
			local collectiveName = child:GetAttribute("Collective")
			local cachedCollective = collectiveName and self.cachedCollectives[collectiveName]
			if cachedCollective then
				table.insert(cachedCollective, child)
			end
			self.cachedNamesToInstances[childName] = child
			self.cachedInstances[child] = true
			child.Destroying:Once(function()
				self.cachedNamesToInstances[childName] = nil
				self.cachedInstances[child] = nil
			end)
		end
	end
	local widget = self.widget
	cacheInstance("Widget", widget)
	if name == "Widget" then
		return widget
	end

	local returnChild
	local function scanChildren(parentInstance)
		for _, child in pairs(parentInstance:GetChildren()) do
			local widgetUID = child:GetAttribute("WidgetUID")
			if widgetUID and widgetUID ~= self.UID then
				 
				 
				continue
			end
			 
			 
			local realChild = Themes.getRealInstance(child)
			if realChild then
				child = realChild
			end
			 
			scanChildren(child)
			if child:IsA("GuiBase") or child:IsA("UIBase") or child:IsA("ValueBase") then
				local childName = child.Name
				cacheInstance(childName, child)
				if childName == name then
					returnChild = child
				end
			end
		end
	end
	scanChildren(widget)
	return returnChild
end

function Icon:getCollective(name)
	 
	 
	 
	 
	 
	 
	local collective = self.cachedCollectives[name]
	if collective then
		return collective
	end
	collective = {}
	for instance, _ in pairs(self.cachedInstances) do
		if instance:GetAttribute("Collective") == name then
			table.insert(collective, instance)
		end
	end
	self.cachedCollectives[name] = collective
	return collective
end

function Icon:getInstanceOrCollective(collectiveOrInstanceName)
	 
	 
	local instances = {}
	local instance = self:getInstance(collectiveOrInstanceName)
	if instance then
		table.insert(instances, instance)
	end
	if #instances == 0 then
		instances = self:getCollective(collectiveOrInstanceName)
	end
	return instances
end

function Icon:getStateGroup(iconState)
	local chosenState = iconState or self.activeState
	local stateGroup = self.appearance[chosenState]
	if not stateGroup then
		stateGroup = {}
		self.appearance[chosenState] = stateGroup
	end
	return stateGroup
end

function Icon:refreshAppearance(instance, specificProperty)
	Themes.refresh(self, instance, specificProperty)
	return self
end

function Icon:refresh()
	self:refreshAppearance(self.widget)
	self.updateSize:Fire()
	return self
end

function Icon:updateParent()
	local parentIcon = Icon.getIconByUID(self.parentIconUID)
	if parentIcon then
		parentIcon.updateSize:Fire()
	end
end

function Icon:setBehaviour(collectiveOrInstanceName, property, callback, refreshAppearance)
	 
	 
	local key = collectiveOrInstanceName.."-"..property
	self.customBehaviours[key] = callback
	if refreshAppearance then
		local instances = self:getInstanceOrCollective(collectiveOrInstanceName)
		for _, instance in pairs(instances) do
			self:refreshAppearance(instance, property)
		end
	end
end

function Icon:modifyTheme(modifications, customModificationUID)
	local modificationUID = Themes.modify(self, modifications, customModificationUID)
	return self, modificationUID
end

function Icon:modifyChildTheme(modifications, modificationUID)
	 
	 
	self.childModifications = modifications
	self.childModificationsUID = modificationUID
	for childIconUID, _ in pairs(self.childIconsDict) do
		local childIcon = Icon.getIconByUID(childIconUID)
		childIcon:modifyTheme(modifications, modificationUID)
	end
	self.childThemeModified:Fire()
	return self
end

function Icon:removeModification(modificationUID)
	Themes.remove(self, modificationUID)
	return self
end

function Icon:removeModificationWith(instanceName, property, state)
	Themes.removeWith(self, instanceName, property, state)
	return self
end

function Icon:setTheme(theme)
	Themes.set(self, theme)
	return self
end

function Icon:setEnabled(bool)
	self.isEnabled = bool
	self.enabled = self.isEnabled
	self.widget.Visible = bool
	self:updateParent()
	return self
end

function Icon:select(fromSource, sourceIcon)
	self:setState("Selected", fromSource, sourceIcon)
	return self
end

function Icon:deselect(fromSource, sourceIcon)
	self:setState("Deselected", fromSource, sourceIcon)
	return self
end

function Icon:notify(customClearSignal, noticeId)
	 
	 
	 
	 
	local notice = self.notice
	if not notice then
		notice = __BUNDLED_MODULES["Elements/Notice"]()(self, Icon)
		self.notice = notice
	end
	self.noticeStarted:Fire(customClearSignal, noticeId)
	return self
end

function Icon:clearNotices()
	self.endNotices:Fire()
	return self
end

function Icon:disableOverlay(bool)
	self.overlayDisabled = bool
	return self
end
Icon.disableStateOverlay = Icon.disableOverlay

function Icon:setImage(imageId, iconState)
	self:modifyTheme({"IconImage", "Image", imageId, iconState})
	
	 
	__hubSpawn(function()
		local newIdContent = if tonumber(imageId) then `rbxassetid://{imageId}` else imageId
		local initialAssetFetchStatus = ContentProvider:GetAssetFetchStatus(newIdContent)
	
		if initialAssetFetchStatus ~= Enum.AssetFetchStatus.Success then
			pcall(ContentProvider.PreloadAsync, ContentProvider, { newIdContent })
		end
	end)
		
	return self
end

function Icon:setLabel(text, iconState)
	self:modifyTheme({"IconLabel", "Text", text, iconState})
	return self
end

function Icon:setOrder(int, iconState)
	 
	 
	local newInt = int*100
	self:modifyTheme({"IconSpot", "LayoutOrder", newInt, iconState})
	self:modifyTheme({"Widget", "LayoutOrder", newInt, iconState})
	return self
end

function Icon:setCornerRadius(udim, iconState)
	self:modifyTheme({"IconCorners", "CornerRadius", udim, iconState})
	return self
end

function Icon:align(leftCenterOrRight, isFromParentIcon)
	 
	local direction = tostring(leftCenterOrRight):lower()
	if direction == "mid" or direction == "centre" then
		direction = "center"
	end
	if direction ~= "left" and direction ~= "center" and direction ~= "right" then
		direction = "left"
	end
	local finalDirection = string.upper(string.sub(direction, 1, 1))..string.sub(direction, 2)
	
	 
	 
	local overrideHolders = Icon.topbarHoldersOverride
	local alignmentHolder
	local screenGui
	if overrideHolders and overrideHolders[finalDirection] then
		alignmentHolder = overrideHolders[finalDirection]
		screenGui = alignmentHolder:FindFirstAncestorWhichIsA("ScreenGui") or Icon.topbarPrimaryScreenGuiOverride
	else
		screenGui = (direction == "center" and Icon.container.TopbarCentered) or Icon.container.TopbarStandard
		local holders = screenGui.Holders
		alignmentHolder = holders[finalDirection]
	end
	if not isFromParentIcon then
		self.originalAlignment = finalDirection
	end
	local joinedFrame = self.joinedFrame
	self.screenGui = screenGui
	self.alignmentHolder = alignmentHolder
	if not self.isDestroyed then
		self.widget.Parent = joinedFrame or alignmentHolder
	end
	self.alignment = finalDirection
	self.alignmentChanged:Fire(finalDirection)
	Icon.iconChanged:Fire(self)
	return self
end
Icon.setAlignment = Icon.align

function Icon:setLeft()
	self:setAlignment("Left")
	return self
end

function Icon:setMid()
	self:setAlignment("Center")
	return self
end

function Icon:setRight()
	self:setAlignment("Right")
	return self
end

function Icon:setWidth(offsetMinimum, iconState)
	 
	 
	 
	self:modifyTheme({"Widget", "DesiredWidth", offsetMinimum, iconState})
	return self
end

function Icon:setImageScale(number, iconState)
	self:modifyTheme({"IconImageScale", "Value", number, iconState})
	return self
end

function Icon:setImageRatio(number, iconState)
	self:modifyTheme({"IconImageRatio", "AspectRatio", number, iconState})
	return self
end

function Icon:setTextSize(number, iconState)
	self:modifyTheme({"IconLabel", "TextSize", number, iconState})
	return self
end

function Icon:setTextFont(font, fontWeight, fontStyle, iconState)
	fontWeight = fontWeight or Enum.FontWeight.Regular
	fontStyle = fontStyle or Enum.FontStyle.Normal
	local fontFace
	local fontType = typeof(font)
	if fontType == "number" then
		fontFace = Font.fromId(font, fontWeight, fontStyle)
	elseif fontType == "EnumItem" then
		fontFace = Font.fromEnum(font)
	elseif fontType == "string" then
		if not font:match("rbxasset") then
			fontFace = Font.fromName(font, fontWeight, fontStyle)
		end
	end
	if not fontFace then
		fontFace = Font.new(font, fontWeight, fontStyle)
	end
	self:modifyTheme({"IconLabel", "FontFace", fontFace, iconState})
	return self
end

function Icon:setTextColor(Color, iconState)
	if Color == nil or Color == "" or (type(Color) ~= "userdata" or typeof(Color) ~= "Color3") then
		if Color ~= nil and Color ~= "" then
			warn("setTextColor item must be a Color3 value! Changed the color to white.")
		end
		Color = Color3.fromRGB(255, 255, 255)
	end

	self:modifyTheme({"IconLabel", "TextColor3", Color, iconState})
	return self
end

function Icon:bindToggleItem(guiObjectOrLayerCollector)
	if not guiObjectOrLayerCollector:IsA("GuiObject") and not guiObjectOrLayerCollector:IsA("LayerCollector") then
		error("Toggle item must be a GuiObject or LayerCollector!")
	end
	self.toggleItems[guiObjectOrLayerCollector] = true
	self:_updateSelectionInstances()
	return self
end

function Icon:unbindToggleItem(guiObjectOrLayerCollector)
	self.toggleItems[guiObjectOrLayerCollector] = nil
	self:_updateSelectionInstances()
	return self
end

function Icon:_updateSelectionInstances()
	 
	 
	for guiObjectOrLayerCollector, _ in pairs(self.toggleItems) do
		local buttonInstancesArray = {}
		for _, instance in pairs(guiObjectOrLayerCollector:GetDescendants()) do
			if (instance:IsA("TextButton") or instance:IsA("ImageButton")) and instance.Active then
				table.insert(buttonInstancesArray, instance)
			end
		end
		self.toggleItems[guiObjectOrLayerCollector] = buttonInstancesArray
	end
end

function Icon:_setToggleItemsVisible(bool, fromSource, sourceIcon)
	for toggleItem, _ in pairs(self.toggleItems) do
		if not sourceIcon or sourceIcon == self or sourceIcon.toggleItems[toggleItem] == nil then
			local property = "Visible"
			if toggleItem:IsA("LayerCollector") then
				property = "Enabled"
			end
			toggleItem[property] = bool
		end
	end
end

function Icon:bindEvent(iconEventName, eventFunction)
	local event = self[iconEventName]
	assert(event and typeof(event) == "table" and event.Connect, "argument[1] must be a valid topbarplus icon event name!")
	assert(typeof(eventFunction) == "function", "argument[2] must be a function!")
	self.bindedEvents[iconEventName] = __hubConnect(event, function(...)
		eventFunction(self, ...)
	end)
	return self
end

function Icon:unbindEvent(iconEventName)
	local eventConnection = self.bindedEvents[iconEventName]
	if eventConnection then
		eventConnection:Disconnect()
		self.bindedEvents[iconEventName] = nil
	end
	return self
end

function Icon:bindToggleKey(keyCodeEnum)
	assert(typeof(keyCodeEnum) == "EnumItem", "argument[1] must be a KeyCode EnumItem!")
	self.bindedToggleKeys[keyCodeEnum] = true
	self.toggleKeyAdded:Fire(keyCodeEnum)
	self:setCaption("_hotkey_")
	return self
end

function Icon:unbindToggleKey(keyCodeEnum)
	assert(typeof(keyCodeEnum) == "EnumItem", "argument[1] must be a KeyCode EnumItem!")
	self.bindedToggleKeys[keyCodeEnum] = nil
	return self
end

function Icon:call(callback, ...)
	local packedArgs = table.pack(...)
	__hubSpawn(function()
		callback(self, table.unpack(packedArgs))
	end)
	return self
end

function Icon:addToJanitor(callback, methodName, index)
	self.janitor:add(callback, methodName, index)
	return self
end

function Icon:lock()
	 
	local clickRegion = self:getInstance("ClickRegion")
	clickRegion.Visible = false
	self.locked = true
	return self
end

function Icon:unlock()
	local clickRegion = self:getInstance("ClickRegion")
	clickRegion.Visible = true
	self.locked = false
	return self
end

function Icon:debounce(seconds)
	self:lock()
	task.wait(seconds)
	self:unlock()
	return self
end

function Icon:autoDeselect(bool)
	 
	 
	if bool == nil then
		bool = true
	end
	self.deselectWhenOtherIconSelected = bool
	return self
end

function Icon:oneClick(bool)
	 
	 
	local singleClickJanitor = self.singleClickJanitor
	singleClickJanitor:Cleanup()
	if bool or bool == nil then
		singleClickJanitor:add(__hubConnect(self.selected, function()
			self:deselect("OneClick", self)
		end))
	end
	self.oneClickEnabled = true
	return self
end

function Icon:setCaption(text)
	if text == "_hotkey_" and (self.captionText) then
		return self
	end
	local captionJanitor = self.captionJanitor
	self.captionJanitor:Cleanup()
	if not text or text == "" then
		self.caption = nil
		self.captionText = nil
		return self
	end
	local caption = captionJanitor:add(__BUNDLED_MODULES["Elements/Caption"]()(self))
	caption:SetAttribute("CaptionText", text)
	self.caption = caption
	self.captionText = text
	return self
end

function Icon:setCaptionHint(keyCodeEnum)
	assert(typeof(keyCodeEnum) == "EnumItem", "argument[1] must be a KeyCode EnumItem!")
	self.fakeToggleKey = keyCodeEnum
	self.fakeToggleKeyChanged:Fire(keyCodeEnum)
	self:setCaption("_hotkey_")
	return self
end

function Icon:leave()
	local joinJanitor = self.joinJanitor
	joinJanitor:Cleanup()
	return self
end

function Icon:joinMenu(parentIcon)
	Utility.joinFeature(self, parentIcon, parentIcon.menuIcons, parentIcon:getInstance("Menu"))
	parentIcon.menuChildAdded:Fire(self)
	return self
end

function Icon:setMenu(arrayOfIcons)
	self.menuSet:Fire(arrayOfIcons)
	return self
end

function Icon:setFixedMenu(arrayOfIcons)
	self:freezeMenu(arrayOfIcons)
	self:setMenu(arrayOfIcons)
end
Icon.setFrozenMenu = Icon.setFixedMenu

function Icon:freezeMenu()
	 
	 
	self:select("FrozenMenu", self)
	self:bindEvent("deselected", function(icon)
		icon:select("FrozenMenu", self)
	end)
	self:modifyTheme({"IconSpot", "Visible", false})
end

function Icon:joinDropdown(parentIcon)
	parentIcon:getDropdown()
	Utility.joinFeature(self, parentIcon, parentIcon.dropdownIcons, parentIcon:getInstance("DropdownScroller"))
	parentIcon.dropdownChildAdded:Fire(self)
	return self
end

function Icon:getDropdown()
	local dropdown = self.dropdown
	if not dropdown then
		dropdown = __BUNDLED_MODULES["Elements/Dropdown"]()(self)
		self.dropdown = dropdown
		self:clipOutside(dropdown)
	end
	return dropdown
end

function Icon:setDropdown(arrayOfIcons)
	self:getDropdown()
	self.dropdownSet:Fire(arrayOfIcons)
	return self
end

function Icon:clipOutside(instance)
	 
	 
	 
	 
	 
	local instanceClone = Utility.clipOutside(self, instance)
	self:refreshAppearance(instance)
	return self, instanceClone
end

function Icon:setIndicator(keyCode)
	 
	 
	 
	local indicator = self.indicator
	if not indicator then
		indicator = self.janitor:add(__BUNDLED_MODULES["Elements/Indicator"]()(self, Icon))
		self.indicator = indicator
	end
	self.indicatorSet:Fire(keyCode)
end

function Icon:convertLabelToNumberSpinner(numberSpinner, callback)
	__hubDefer(function()
		
		local label = self:getInstance("IconLabel")
		label.Transparency = 1
		numberSpinner.Parent = label.Parent
		numberSpinner.Size = UDim2.fromScale(1, 1)
		numberSpinner.AnchorPoint = Vector2.new(0.5, 0.5)
		numberSpinner.Position = UDim2.new(0.5, 0, 0.5, 0)
		numberSpinner.TextXAlignment = Enum.TextXAlignment.Center
		numberSpinner.ClipsDescendants = false

		local propertiesToChangeLabel = {
			"FontFace",
			"BorderSizePixel",
			"BorderColor3",
			"Rotation",
			"TextStrokeTransparency",
			"TextStrokeColor3",
			"TextStrokeTransparency",
			"TextColor3",
		}
		for _, property in ipairs(propertiesToChangeLabel) do
			numberSpinner[property] = label[property]
			self:addToJanitor(__hubConnect(label:GetPropertyChangedSignal(property), function()
				numberSpinner[property] = label[property]
			end))
		end

		local minDigits = 0
		local maxDigits = 8
		local function getSpinnerSizeAndDigitCount()
			local TotalSize = 0
			local numOfDigits = 0
			for i, child in numberSpinner.Frame:GetChildren() do
				local name = string.lower(child.Name)
				if name == "digit" then
					TotalSize += child.AbsoluteSize.X
					numOfDigits += 1
				elseif name == "prefix" or name == "suffix" or name == "comma" then
					if child.Text ~= "" then
						TotalSize += child.AbsoluteSize.X
						numOfDigits += 1
					end
				end
			end
			return TotalSize, numOfDigits
		end
		
		local function getLabelParentContainerXSize()
			local firstParent = label.Parent
			local nextParent = firstParent and firstParent.Parent
			if nextParent == nil then
				return 0
			end
			if nextParent.IconImage.Visible == true then
				return numberSpinner.Frame.AbsoluteSize.X + label.Parent.Parent.IconImage.AbsoluteSize.X
			else
				return nextParent.AbsoluteSize.X
			end
		end
		local function getNumberSpinnerXSize()
			return numberSpinner.Frame.AbsoluteSize.X
		end

		local function adjustSize()
			local totalDigitXSize, numOfDigits = getSpinnerSizeAndDigitCount()
			if numOfDigits < 18 then
				self:setLabel(numberSpinner.Value)
			end

			local NumberSpinnerXSize = getNumberSpinnerXSize()

			while totalDigitXSize < NumberSpinnerXSize and self.isDestroyed ~= true do
				task.wait(0.05)
				if numOfDigits > minDigits and numOfDigits < maxDigits then
					numberSpinner.TextSize = label.TextSize
					break
				else
					numberSpinner.TextSize += 1
				end

				NumberSpinnerXSize = getNumberSpinnerXSize()
				totalDigitXSize, numOfDigits = getSpinnerSizeAndDigitCount()
			end

			local labelParentContainerXSize = getLabelParentContainerXSize()
			while totalDigitXSize > labelParentContainerXSize and self.isDestroyed ~= true do
				task.wait(0.05)
				if numOfDigits < maxDigits and numOfDigits > minDigits then
					numberSpinner.TextSize = label.TextSize
					break
				else
					numberSpinner.TextSize -= 1
				end

				labelParentContainerXSize = getLabelParentContainerXSize()
				totalDigitXSize, numOfDigits = getSpinnerSizeAndDigitCount()
			end
		end

		self:addToJanitor(__hubConnect(numberSpinner.Frame.ChildAdded, adjustSize))
		self:addToJanitor(__hubConnect(numberSpinner.Frame.ChildRemoved, adjustSize))
		self:addToJanitor(__hubConnect(self.iconAdded, function()
			task.wait(1)
			adjustSize()
		end))

		self:updateParent()

		 
		numberSpinner.Name = "LabelSpinner"
		numberSpinner.Prefix = "$"
		numberSpinner.Commas = true
		numberSpinner.Decimals = 0
		numberSpinner.Duration = 0.25
		numberSpinner.Value = 10
		task.wait(0.2)
		
		if typeof(callback) == "function" then
			callback()
		end
		
	end)
	return self
end



 
function Icon:destroy()
	if self.isDestroyed then
		return
	end
	self:clearNotices()
	if self.parentIconUID then
		self:leave()
	end
	self.isDestroyed = true
	self.janitor:Destroy()
	Icon.iconRemoved:Fire(self)
end
Icon.Destroy = Icon.destroy


function Icon.shutdown()
    if __hubRuntime.stopped then
        return
    end
    __hubStopRuntime()
    local icons = {}
    for _, item in pairs(Icon.iconsDictionary) do
        table.insert(icons, item)
    end
    for _, item in ipairs(icons) do
        pcall(function()
            item:destroy()
        end)
    end
    for _, screenGui in pairs(Icon.container) do
        pcall(function()
            screenGui:Destroy()
        end)
    end
end

return Icon :: Types.StaticIcon

end

return __BUNDLED_MODULES["main"]()
    end)
    if not ok then
        __hubStopRuntime()
        return nil, result
    end
    cachedIcon = result
    return cachedIcon
end

local function shutdownIcon()
    local current = cachedIcon
    cachedIcon = nil
    if current then
        local ok, err = pcall(current.shutdown)
        if not ok then
            warn("[TopBarHub] Topbar shutdown failed:", err)
        end
    end
end

local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local colors = {
	panel = Color3.fromRGB(28, 30, 32),
	surface = Color3.fromRGB(32, 34, 39),
	border = Color3.fromRGB(73, 75, 77),
	text = Color3.fromRGB(213, 215, 221),
	title = Color3.fromRGB(250, 250, 251),
	muted = Color3.fromRGB(141, 143, 144),
	accent = Color3.fromRGB(51, 95, 255),
	track = Color3.fromRGB(68, 70, 75),
}
local fontPath = "rbxasset://fonts/families/BuilderSans.json"
local regular = Font.new(fontPath, Enum.FontWeight.Regular)
local medium = Font.new(fontPath, Enum.FontWeight.Medium)
local semibold = Font.new(fontPath, Enum.FontWeight.SemiBold)

local Library = { _windows = {}, _order = 0, _disposed = false }
local memoryConfig = environment.__TopBarHubMemory
if type(memoryConfig) ~= "table" then
	memoryConfig = {}
	environment.__TopBarHubMemory = memoryConfig
end
local memoryDirty = environment.__TopBarHubMemoryDirty
if type(memoryDirty) ~= "table" then
	memoryDirty = {}
	environment.__TopBarHubMemoryDirty = memoryDirty
end
local Window = {}
Window.__index = Window
local Section = {}
Section.__index = Section
local Tab = {}
Tab.__index = Tab

local function make(className, properties, parent)
	local item = Instance.new(className)
	for property, value in pairs(properties) do
		item[property] = value
	end
	item.Parent = parent
	return item
end

local function round(parent, radius)
	make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function textLabel(parent, text, size, color, font)
	return make("TextLabel", {
		BackgroundTransparency = 1,
		FontFace = font or regular,
		Size = UDim2.new(1, 0, 1, 0),
		Text = text,
		TextColor3 = color or colors.text,
		TextSize = size or 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
end

local function callback(fn, ...)
	if type(fn) == "function" then
		local ok, err = pcall(fn, ...)
		if not ok then
			warn("Top Bar Hub callback: " .. tostring(err))
		end
	end
end

local function bind(owner, signal, fn)
	local connection = signal:Connect(fn)
	table.insert(owner._connections, connection)
	return connection
end

local function remove(array, value)
	for index = #array, 1, -1 do
		if array[index] == value then
			table.remove(array, index)
			return
		end
	end
end

local function cleanId(value)
	return tostring(value or "top_bar_hub"):gsub("[^%w_%-]", "_")
end

local function executorFunction(name)
	local fn = environment and environment[name]
	if type(fn) == "function" then
		return fn
	end
	fn = _G[name]
	if type(fn) == "function" then
		return fn
	end
	if type(getfenv) == "function" then
		local ok, globals = pcall(getfenv)
		if ok and type(globals) == "table" and type(globals[name]) == "function" then
			return globals[name]
		end
	end
	return nil
end

local function assetUri(value)
	if type(value) == "number" and value > 0 and value < 1e16 and value % 1 == 0 then
		return "rbxassetid://" .. string.format("%.0f", value)
	end
	if type(value) == "string" then
		if value:match("^%d+$") then
			return "rbxassetid://" .. value
		end
		if value:match("^rbxassetid://%d+$") or value:match("^rbxasset://textures/.+") then
			return value
		end
	end
	return nil
end

local function resolveIcon(spec)
	if type(spec) == "number" then
		return "Image", assetUri(spec)
	end
	if type(spec) == "string" then
		local uri = assetUri(spec)
		return uri and "Image" or "Text", uri or spec
	end
	if type(spec) == "table" then
		local mode = string.lower(tostring(spec.mode or spec.Mode or "Text"))
		local value = spec.value or spec.Value
		if mode == "image" then
			return "Image", assetUri(value)
		elseif mode == "text" then
			return "Text", tostring(value or "")
		end
	end
	return nil, nil
end

local function getViewport()
	local camera = Workspace.CurrentCamera
	return camera and camera.ViewportSize or Vector2.new(1280, 720)
end

local function topbarBottom()
	local bottom = 48
	local ok, inset = pcall(function()
		return GuiService:GetGuiInset()
	end)
	if ok and typeof(inset) == "Vector2" then
		bottom = math.max(bottom, inset.Y)
	end
	local rectOk, rect = pcall(function()
		return GuiService.TopbarInset
	end)
	if rectOk and typeof(rect) == "Rect" then
		bottom = math.max(bottom, rect.Max.Y)
	end
	return bottom
end

local function positionBounds(viewport, width, height)
	local maxX = math.max(8, viewport.X - width - 8)
	local maxY = math.max(8, viewport.Y - height - 8)
	local minY = math.min(topbarBottom() + 8, maxY)
	return maxX, minY, maxY
end

local function parentGui(gui)
	local candidates = {}
	local hidden = executorFunction("gethui")
	if hidden then
		local ok, parent = pcall(hidden)
		if ok and typeof(parent) == "Instance" then
			table.insert(candidates, parent)
		end
	end
	table.insert(candidates, CoreGui)
	if localPlayer then
		local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui") or localPlayer:WaitForChild("PlayerGui", 5)
		if playerGui then
			table.insert(candidates, playerGui)
		end
	end
	for _, parent in ipairs(candidates) do
		local ok = pcall(function()
			gui.Parent = parent
		end)
		if ok and gui.Parent == parent then
			return true
		end
	end
	return false
end

local function queueSave(window)
	if window._destroyed or window._loading or window._saveTask then
		return
	end
	window._saveTask = task.delay(0.35, function()
		window._saveTask = nil
		if not window._destroyed then
			window:SaveConfig()
		end
	end)
end

local function stopPanelMotion(window)
	if window._panelMotion then
		window._panelMotion:Disconnect()
		window._panelMotion = nil
	end
end

local function stopBodyMotion(window)
	if window._bodyMotionConnection then
		window._bodyMotionConnection:Disconnect()
		window._bodyMotionConnection = nil
	end
	if window._bodyMotion then
		window._bodyMotion:Cancel()
		window._bodyMotion:Destroy()
		window._bodyMotion = nil
	end
end

local reposition
local function startBodyMotion(window)
	if window._destroyed or not window._open or not window._panel.Visible then return end
	local wasMoving = window._bodyMotion ~= nil
	local currentY = window._body.Position.Y.Offset
	stopBodyMotion(window)
	local y = 50 + (window._tabStrip.Visible and 36 or 0)
	window._body.Position = UDim2.fromOffset(8, wasMoving and currentY or y + 6)
	local tween = TweenService:Create(window._body,
		TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
		{ Position = UDim2.fromOffset(8, y) })
	window._bodyMotion = tween
	window._bodyMotionConnection = tween.Completed:Connect(function()
		if window._bodyMotion ~= tween then return end
		window._bodyMotionConnection:Disconnect()
		window._bodyMotionConnection = nil
		window._bodyMotion = nil
		tween:Destroy()
		reposition(window)
	end)
	tween:Play()
end

local function startPanelMotion(window)
	if window._panelMotion or window._destroyed or window._tween or not window._open or not window._panel.Visible then
		return
	end
	local currentSize = window._panel.Size
	local currentPosition = window._panel.Position
	if math.abs(currentSize.Y.Offset - window._panelHeight) < 0.6
		and (window._dragging or (math.abs(currentPosition.X.Offset - window._targetPanelX) < 0.6
			and math.abs(currentPosition.Y.Offset - window._targetPanelY) < 0.6)) then
		window._panel.Size = UDim2.fromOffset(window._panelWidth, window._panelHeight)
		return
	end
	window._panelMotion = RunService.RenderStepped:Connect(function(dt)
		if window._destroyed or window._tween or not window._open then
			stopPanelMotion(window)
			return
		end
		local panel = window._panel
		local currentHeight = panel.Size.Y.Offset
		local targetHeight = window._panelHeight
		local current = panel.Position
		local targetX = window._dragging and current.X.Offset or window._targetPanelX
		local targetY = window._dragging and current.Y.Offset or window._targetPanelY
		local alpha = 1 - math.exp(-math.clamp(dt, 0, 0.1) * 16)
		local height = currentHeight + (targetHeight - currentHeight) * alpha
		local x = current.X.Offset + (targetX - current.X.Offset) * alpha
		local y = current.Y.Offset + (targetY - current.Y.Offset) * alpha
		if math.abs(height - targetHeight) < 0.6 then height = targetHeight end
		if math.abs(x - targetX) < 0.6 then x = targetX end
		if math.abs(y - targetY) < 0.6 then y = targetY end
		panel.Size = UDim2.fromOffset(window._panelWidth, height)
		if not window._dragging then panel.Position = UDim2.fromOffset(x, y) end
		if height == targetHeight and x == targetX and y == targetY then
			stopPanelMotion(window)
		end
	end)
end

reposition = function(window)
	if window._destroyed then
		return
	end
	local viewport = getViewport()
	local width = math.max(1, math.min(310, viewport.X - 16))
	local tabHeight = window._tabStrip.Visible and 36 or 0
	local desiredHeight = math.max(106 + tabHeight, window._listLayout.AbsoluteContentSize.Y + 62 + tabHeight)
	local height = math.min(430, desiredHeight, math.max(1, viewport.Y - 16))
	local maxX, minY, maxY = positionBounds(viewport, width, height)
	local x, y
	if window._position then
		x = 8 + window._position.x * (maxX - 8)
		y = minY + window._position.y * (maxY - minY)
	else
		x, y = 48, minY
		local icon = window._icon
		local widget = icon and icon.widget
		if widget and widget.Parent then
			local wx, ww = widget.AbsolutePosition.X, widget.AbsoluteSize.X
			if ww > 0 and wx >= 0 and wx + ww <= viewport.X + 4 then
				x = wx
			end
		end
	end
	x = math.clamp(x, 8, maxX)
	y = math.clamp(y, minY, maxY)
	window._panelWidth = width
	window._panelHeight = height
	window._targetPanelX = math.floor(x + 0.5)
	window._targetPanelY = math.floor(y + 0.5)
	if not window._bodyMotion then
		window._body.Position = UDim2.fromOffset(8, 50 + tabHeight)
	end
	window._body.Size = UDim2.new(1, -16, 1, -54 - tabHeight)
	if window._tween then
		return
	end
	if window._open and window._panel.Visible then
		startPanelMotion(window)
	else
		stopPanelMotion(window)
		window._panel.Position = UDim2.fromOffset(window._targetPanelX, window._targetPanelY)
		window._panel.Size = UDim2.fromOffset(width, window._open and height or 0)
	end
end

local function rememberPosition(window)
	local viewport = getViewport()
	local maxX, minY, maxY = positionBounds(viewport, window._panelWidth, window._panelHeight)
	local offset = window._panel.Position
	window._position = {
		x = math.clamp((offset.X.Offset - 8) / math.max(1, maxX - 8), 0, 1),
		y = math.clamp((offset.Y.Offset - minY) / math.max(1, maxY - minY), 0, 1),
	}
end

local function animate(window, shouldOpen)
	if window._destroyed or window._open == shouldOpen then
		return
	end
	local startHeight = window._panel.Visible and window._panel.Size.Y.Offset or 0
	window._open = shouldOpen
	stopPanelMotion(window)
	stopBodyMotion(window)
	if window._tween then
		local previous = window._tween
		window._tween = nil
		previous:Cancel()
		previous:Destroy()
	end
	if shouldOpen then
		reposition(window)
		stopPanelMotion(window)
	end
	window._panel.Size = UDim2.fromOffset(window._panelWidth, startHeight)
	window._panel.Visible = true
	local tween = TweenService:Create(window._panel,
		TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
		{ Size = UDim2.fromOffset(window._panelWidth, shouldOpen and window._panelHeight or 0) })
	window._tween = tween
	local connection
	connection = tween.Completed:Connect(function()
		connection:Disconnect()
		if window._tween == tween then
			window._tween = nil
			reposition(window)
			if not window._open then
				window._panel.Visible = false
			end
		end
		tween:Destroy()
	end)
	tween:Play()
end

function Window:Show()
	if not self._destroyed then
		self._icon:select()
		animate(self, true)
	end
	return self
end

function Window:Hide()
	if not self._destroyed then
		self._icon:deselect()
		animate(self, false)
	end
	return self
end

function Window:Toggle()
	return self._open and self:Hide() or self:Show()
end

function Window:SetTitle(title)
	if not self._destroyed then
		self._title.Text = tostring(title)
		self._icon:setName(tostring(title))
	end
	return self
end

function Window:SetIcon(spec)
	if self._destroyed then
		return false
	end
	local mode, value = resolveIcon(spec)
	if not mode or not value or value == "" then
		return false
	end
	local ok = pcall(function()
		if mode == "Image" then
			self._icon:modifyTheme({ "IconImage", "Image", value })
			self._icon:setLabel("")
		else
			self._icon:modifyTheme({ "IconImage", "Image", "" })
			self._icon:setLabel(value)
		end
	end)
	if ok then
		self._iconSpec = { mode = mode, value = value }
	end
	return ok
end

function Window:SaveConfig()
	if self._destroyed then
		return false, "window destroyed"
	end
	local values = table.clone(self._savedValues)
	for id, control in pairs(self._controls) do
		if control.Persist and type(control.Get) == "function" then
			values[id] = control:Get()
		end
	end
	local data = { version = 1, position = self._position, values = values }
	memoryConfig[self.ConfigFile] = data
	memoryDirty[self.ConfigFile] = true
	self._savedValues = table.clone(values)
	local write = executorFunction("writefile")
	if not write then
		return true, "session only"
	end
	local encodedOk, encoded = pcall(function()
		return HttpService:JSONEncode(data)
	end)
	if not encodedOk then
		return false, tostring(encoded)
	end
	local ok, err = pcall(write, self.ConfigFile, encoded)
	if ok then
		memoryDirty[self.ConfigFile] = false
		return true
	end
	return false, tostring(err)
end

function Window:LoadConfig()
	if self._destroyed then
		return false, "window destroyed"
	end
	local data = memoryDirty[self.ConfigFile] and memoryConfig[self.ConfigFile] or nil
	local read = executorFunction("readfile")
	local exists = executorFunction("isfile")
	local readDisk = read ~= nil
	if readDisk and exists then
		local ok, found = pcall(exists, self.ConfigFile)
		if ok and not found then
			readDisk = false
		end
	end
	if readDisk and not data then
		local readOk, raw = pcall(read, self.ConfigFile)
		if readOk then
			local decodeOk, decoded = pcall(function()
				return HttpService:JSONDecode(raw)
			end)
			if decodeOk and type(decoded) == "table" then
				data = decoded
			end
		end
	end
	data = data or memoryConfig[self.ConfigFile]
	if type(data) ~= "table" then return false, "config missing or invalid" end
	self._savedValues = type(data.values) == "table" and table.clone(data.values) or {}
	local position = data.position
	if type(position) == "table" and type(position.x) == "number" and type(position.y) == "number"
		and position.x == position.x and position.y == position.y then
		self._position = { x = math.clamp(position.x, 0, 1), y = math.clamp(position.y, 0, 1) }
	else
		self._position = nil
	end
	self._loading = true
	for id, control in pairs(self._controls) do
		if control.Persist and self._savedValues[id] ~= nil then
			control:Set(self._savedValues[id], true)
		end
	end
	self._loading = false
	reposition(self)
	return true
end

function Window:ResetPosition()
	if not self._destroyed then
		self._position = nil
		reposition(self)
		queueSave(self)
	end
	return self
end

local toastTones = {
	info = colors.accent,
	success = Color3.fromRGB(66, 171, 112),
	warning = Color3.fromRGB(239, 181, 72),
	error = Color3.fromRGB(232, 92, 91),
}

local function notificationHost(window)
	if window._toastHost and window._toastHost.Parent then
		return window._toastHost
	end
	local viewport = getViewport()
	local host = make("Frame", {
		Name = "Notifications",
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(math.max(1, math.min(296, viewport.X - 32)), math.max(1, viewport.Y - 80)),
		ZIndex = 100,
	}, window._gui)
	make("UIListLayout", {
		Padding = UDim.new(0, 7),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
	}, host)
	window._toastHost = host
	window._toasts = window._toasts or {}
	return host
end

local function clearWindowNotifications(window)
	if window._toasts then
		for index = #window._toasts, 1, -1 do
			window._toasts[index]:Dismiss(true)
		end
		window._toasts = nil
	end
	if window._toastHost then
		window._toastHost:Destroy()
		window._toastHost = nil
	end
end

function Window:Notify(config)
	if self._destroyed then
		return nil, "window destroyed"
	end
	if type(config) ~= "table" then
		config = { Text = tostring(config or "") }
	end
	local title = tostring(config.Title or "Notice")
	local body = tostring(config.Text or config.Description or "")
	local tone = toastTones[string.lower(tostring(config.Type or "info"))] or toastTones.info
	local duration = tonumber(config.Duration)
	if not duration or duration ~= duration then duration = 4 end
	duration = math.clamp(duration, 0, 60)

	local host = notificationHost(self)
	if #self._toasts >= 3 then
		self._toasts[1]:Dismiss(true)
	end
	self._toastOrder = (self._toastOrder or 0) + 1
	local height = body ~= "" and 70 or 47
	local row = make("Frame", {
		BackgroundTransparency = 1,
		LayoutOrder = self._toastOrder,
		Size = UDim2.new(1, 0, 0, height),
		ZIndex = 101,
	}, host)
	local card = make("Frame", {
		BackgroundColor3 = colors.panel,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Position = UDim2.new(1, 12, 0, 0),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 102,
	}, row)
	round(card, 7)
	make("UIStroke", {
		Color = colors.border,
		Thickness = 1,
		Transparency = 0.35,
	}, card)
	make("Frame", {
		BackgroundColor3 = tone,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 9),
		Size = UDim2.new(0, 3, 1, -18),
		ZIndex = 103,
	}, card)
	local titleLabel = textLabel(card, title, 13, colors.title, semibold)
	titleLabel.Position = UDim2.fromOffset(13, 7)
	titleLabel.Size = UDim2.new(1, -45, 0, 23)
	titleLabel.ZIndex = 103
	if body ~= "" then
		local bodyLabel = textLabel(card, body, 12, colors.text, regular)
		bodyLabel.Position = UDim2.fromOffset(13, 29)
		bodyLabel.Size = UDim2.new(1, -26, 0, 34)
		bodyLabel.TextWrapped = true
		bodyLabel.TextYAlignment = Enum.TextYAlignment.Top
		bodyLabel.ZIndex = 103
	end
	local close = make("TextButton", {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		FontFace = regular,
		Position = UDim2.new(1, -32, 0, 4),
		Size = UDim2.fromOffset(27, 27),
		Text = "×",
		TextColor3 = colors.muted,
		TextSize = 17,
		ZIndex = 103,
	}, card)

	local toast = {
		_row = row,
		_card = card,
		_window = self,
		_connections = {},
		_destroyed = false,
		_closing = false,
	}
	local function stopTween()
		if toast._tweenConnection then
			toast._tweenConnection:Disconnect()
			toast._tweenConnection = nil
		end
		if toast._tween then
			toast._tween:Cancel()
			toast._tween:Destroy()
			toast._tween = nil
		end
	end
	local function finish()
		if toast._destroyed then return end
		toast._destroyed = true
		if toast._timeoutThread and toast._timeoutThread ~= coroutine.running() then
			pcall(task.cancel, toast._timeoutThread)
		end
		toast._timeoutThread = nil
		stopTween()
		for _, connection in ipairs(toast._connections) do
			connection:Disconnect()
		end
		toast._row:Destroy()
		if self._toasts then remove(self._toasts, toast) end
	end
	local function moveTo(position, seconds, after)
		stopTween()
		local tween = TweenService:Create(card,
			TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Position = position })
		toast._tween = tween
		toast._tweenConnection = tween.Completed:Connect(function(state)
			if toast._tween ~= tween then return end
			toast._tweenConnection:Disconnect()
			toast._tweenConnection = nil
			toast._tween = nil
			tween:Destroy()
			if state == Enum.PlaybackState.Completed and after then after() end
		end)
		tween:Play()
	end
	function toast:Dismiss(immediate)
		if self._destroyed then return self end
		if immediate then
			finish()
		elseif not self._closing then
			self._closing = true
			if self._timeoutThread and self._timeoutThread ~= coroutine.running() then
				pcall(task.cancel, self._timeoutThread)
			end
			self._timeoutThread = nil
			moveTo(UDim2.new(1, 12, 0, 0), 0.16, finish)
		end
		return self
	end
	bind(toast, close.MouseButton1Click, function() toast:Dismiss() end)
	table.insert(self._toasts, toast)
	moveTo(UDim2.fromOffset(0, 0), 0.2)
	if duration > 0 then
		toast._timeoutThread = task.delay(duration, function()
			toast._timeoutThread = nil
			toast:Dismiss()
		end)
	end
	return toast
end

function Library:Notify(config)
	if self._disposed then return nil, "library unloaded" end
	local window
	for _, candidate in pairs(self._windows) do
		if not candidate._destroyed and candidate._open then
			window = candidate
			break
		end
	end
	if not window then
		for _, candidate in pairs(self._windows) do
			if not candidate._destroyed then
				window = candidate
				break
			end
		end
	end
	if not window then return nil, "no window" end
	return window:Notify(config)
end

function Window:Destroy()
	if self._destroyed then
		return
	end
	if self._saveTask then
		self:SaveConfig()
	end
	self._destroyed = true
	stopPanelMotion(self)
	stopBodyMotion(self)
	if self._saveTask then
		pcall(task.cancel, self._saveTask)
		self._saveTask = nil
	end
	if self._tween then
		local previous = self._tween
		self._tween = nil
		previous:Cancel()
		previous:Destroy()
	end
	for index = #self._sections, 1, -1 do
		self._sections[index]:Destroy()
	end
	for index = #self._tabs, 1, -1 do
		self._tabs[index]:Destroy()
	end
	for _, connection in ipairs(self._connections) do
		pcall(function() connection:Disconnect() end)
	end
	clearWindowNotifications(self)
	self._gui:Destroy()
	pcall(function() self._icon:destroy() end)
	if Library._windows[self.Id] == self then
		Library._windows[self.Id] = nil
	end
	if not next(Library._windows) then
		shutdownIcon()
	end
end

local function newControl(section, config, row, kind, persistent)
	section._count += 1
	local id = tostring(config.Id or (section._index .. "/" .. section._count))
	local window = section._window
	if window._controls[id] then
		row:Destroy()
		error("Duplicate control Id: " .. id, 3)
	end
	local control = {
		Id = id,
		Kind = kind,
		Persist = persistent and config.Persist ~= false or false,
		_row = row,
		_section = section,
		_connections = {},
		_destroyed = false,
	}
	function control:Destroy()
		if self._destroyed then return end
		self._destroyed = true
		for _, connection in ipairs(self._connections) do
			pcall(function() connection:Disconnect() end)
		end
		if window._controls[self.Id] == self then
			window._controls[self.Id] = nil
		end
		window._savedValues[self.Id] = nil
		remove(section._controls, self)
		self._row:Destroy()
		reposition(window)
		queueSave(window)
	end
	window._controls[id] = control
	table.insert(section._controls, control)
	return control
end

local function savedValue(section, control, default)
	if control.Persist then
		local saved = section._window._savedValues[control.Id]
		if saved ~= nil then
			return saved
		end
	end
	return default
end

local function initialize(control, value)
	local window = control._section._window
	local wasLoading = window._loading
	window._loading = true
	control:Set(value, true)
	window._loading = wasLoading
end

local function controlRow(section, height)
	if section._destroyed or section._window._destroyed then
		error("Section destroyed", 3)
	end
	local row = make("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = section._count + 1,
		Size = UDim2.new(1, 0, 0, height),
	}, section._surface)
	make("Frame", {
		BackgroundColor3 = colors.border,
		BackgroundTransparency = 0.65,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 12, 1, -1),
		Size = UDim2.new(1, -24, 0, 1),
	}, row)
	return row
end

function Section:AddToggle(config)
	config = config or {}
	local row = controlRow(self, 40)
	local label = textLabel(row, tostring(config.Text or "Toggle"), 13, colors.text, regular)
	label.Position = UDim2.fromOffset(12, 0)
	label.Size = UDim2.new(1, -62, 1, 0)
	local track = make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = colors.track,
		BorderSizePixel = 0,
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(31, 18),
	}, row)
	round(track, 9)
	local thumb = make("Frame", {
		BackgroundColor3 = colors.text,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(14, 14),
	}, track)
	round(thumb, 7)
	local button = make("TextButton", {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Text = "",
	}, row)
	local control = newControl(self, config, row, "Toggle", true)
	local value = false
	local motion = {}
	local motionInfo = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local function stopMotion()
		for _, tween in ipairs(motion) do
			tween:Cancel()
			tween:Destroy()
		end
		table.clear(motion)
	end
	function control:Get() return value end
	function control:Set(nextValue, silent)
		if self._destroyed then return self end
		nextValue = not not nextValue
		local changed = nextValue ~= value
		value = nextValue
		local trackColor = value and colors.accent or colors.track
		local thumbPosition = UDim2.fromOffset(value and 15 or 2, 2)
		local thumbColor = value and colors.panel or colors.text
		stopMotion()
		if changed and not silent then
			local trackTween = TweenService:Create(track, motionInfo, { BackgroundColor3 = trackColor })
			local thumbTween = TweenService:Create(thumb, motionInfo, {
				Position = thumbPosition,
				BackgroundColor3 = thumbColor,
			})
			table.insert(motion, trackTween)
			table.insert(motion, thumbTween)
			trackTween:Play()
			thumbTween:Play()
		else
			track.BackgroundColor3 = trackColor
			thumb.Position = thumbPosition
			thumb.BackgroundColor3 = thumbColor
		end
		if changed then
			if not silent then callback(config.Callback, value) end
			if self.Persist then queueSave(self._section._window) end
		end
		return self
	end
	local oldDestroy = control.Destroy
	function control:Destroy()
		stopMotion()
		oldDestroy(self)
	end
	initialize(control, savedValue(self, control, config.Default == true))
	bind(control, button.MouseButton1Click, function() control:Set(not value) end)
	return control
end

function Section:AddButton(config)
	config = config or {}
	local row = controlRow(self, 37)
	local button = make("TextButton", {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		FontFace = medium,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 1, 0),
		Text = tostring(config.Text or "Button"),
		TextColor3 = colors.text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	local arrow = textLabel(row, "›", 19, colors.muted, regular)
	arrow.Position = UDim2.new(1, -29, 0, 0)
	arrow.Size = UDim2.fromOffset(17, 37)
	arrow.TextXAlignment = Enum.TextXAlignment.Center
	local control = newControl(self, config, row, "Button", false)
	function control:SetText(value)
		if not self._destroyed then button.Text = tostring(value) end
		return self
	end
	function control:Fire()
		if not self._destroyed then callback(config.Callback) end
		return self
	end
	bind(control, button.MouseButton1Click, function() control:Fire() end)
	return control
end

function Section:AddSlider(config)
	config = config or {}
	local minimum = tonumber(config.Min) or 0
	local maximum = tonumber(config.Max) or 100
	if maximum < minimum then minimum, maximum = maximum, minimum end
	if maximum == minimum then maximum += 1 end
	local step = math.max(tonumber(config.Step) or 1, 0.000001)
	local row = controlRow(self, 60)
	local label = textLabel(row, tostring(config.Text or "Slider"), 13, colors.text, regular)
	label.Position = UDim2.fromOffset(12, 4)
	label.Size = UDim2.new(1, -85, 0, 25)
	local number = textLabel(row, "", 12, colors.muted, medium)
	number.Position = UDim2.new(1, -75, 0, 4)
	number.Size = UDim2.fromOffset(63, 25)
	number.TextXAlignment = Enum.TextXAlignment.Right
	local bar = make("Frame", {
		BackgroundColor3 = colors.track,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 12, 0, 39),
		Size = UDim2.new(1, -24, 0, 5),
	}, row)
	round(bar, 3)
	local fill = make("Frame", {
		BackgroundColor3 = colors.accent,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(0, 1),
	}, bar)
	round(fill, 3)
	local hit = make("TextButton", {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, -9),
		Size = UDim2.new(1, 0, 0, 23),
		Text = "",
	}, bar)
	local control = newControl(self, config, row, "Slider", true)
	local value = minimum
	function control:Get() return value end
	function control:Set(nextValue, silent)
		if self._destroyed then return self end
		local numeric = tonumber(nextValue)
		if not numeric or numeric ~= numeric then return self end
		numeric = math.clamp(numeric, minimum, maximum)
		numeric = math.clamp(minimum + math.floor((numeric - minimum) / step + 0.5) * step, minimum, maximum)
		local changed = numeric ~= value
		value = numeric
		fill.Size = UDim2.fromScale((value - minimum) / (maximum - minimum), 1)
		number.Text = string.format("%g", value)
		if changed then
			if not silent then callback(config.Callback, value) end
			if self.Persist then queueSave(self._section._window) end
		end
		return self
	end
	initialize(control, savedValue(self, control, config.Default or minimum))
	local dragging = false
	local touchInput
	local function setFromX(x)
		local ratio = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
		control:Set(minimum + ratio * (maximum - minimum))
	end
	bind(control, hit.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			touchInput = input.UserInputType == Enum.UserInputType.Touch and input or nil
			setFromX(input.Position.X)
		end
	end)
	bind(control, UserInputService.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == touchInput) then
			setFromX(input.Position.X)
		end
	end)
	bind(control, UserInputService.InputEnded, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input == touchInput) then
			dragging = false
			touchInput = nil
		end
	end)
	return control
end

function Section:AddDropdown(config)
	config = config or {}
	local row = controlRow(self, 40)
	row.ClipsDescendants = true
	local title = textLabel(row, tostring(config.Text or "Dropdown"), 13, colors.text, regular)
	title.Position = UDim2.fromOffset(12, 0)
	title.Size = UDim2.new(0.48, -12, 0, 40)
	local choice = make("TextButton", {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		FontFace = medium,
		Position = UDim2.new(0.48, 0, 0, 0),
		Size = UDim2.new(0.52, -31, 0, 40),
		Text = "Select",
		TextColor3 = colors.muted,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, row)
	local arrowButton = make("TextButton", {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -31, 0, 0),
		Size = UDim2.fromOffset(19, 40),
		Text = "",
	}, row)
	local chevron = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(13, 13),
	}, arrowButton)
	make("Frame", {
		BackgroundColor3 = colors.muted,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(1, 4),
		Rotation = 45,
		Size = UDim2.fromOffset(8, 2),
	}, chevron)
	make("Frame", {
		BackgroundColor3 = colors.muted,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(6, 4),
		Rotation = -45,
		Size = UDim2.fromOffset(8, 2),
	}, chevron)
	local optionArea = make("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(8, 40),
		Size = UDim2.new(1, -16, 0, 0),
		Visible = false,
	}, row)
	local optionLayout = make("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, optionArea)
	local control = newControl(self, config, row, "Dropdown", true)
	local value
	local options = {}
	local open = false
	local optionConnections = {}
	local hoverTweens = {}
	local expansionTween
	local expansionConnection
	local chevronTween
	local function stopHoverTweens()
		for button, tween in pairs(hoverTweens) do
			tween:Cancel()
			tween:Destroy()
			hoverTweens[button] = nil
		end
	end
	local function setHovered(button, hovered)
		local previous = hoverTweens[button]
		if previous then
			previous:Cancel()
			previous:Destroy()
		end
		local tween = TweenService:Create(button,
			TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundColor3 = hovered and Color3.fromRGB(48, 52, 60) or colors.panel,
				BackgroundTransparency = hovered and 0.08 or 0.15,
				TextColor3 = hovered and colors.title or colors.text,
			})
		hoverTweens[button] = tween
		tween:Play()
	end
	local function stopExpansion()
		if expansionConnection then
			expansionConnection:Disconnect()
			expansionConnection = nil
		end
		if expansionTween then
			expansionTween:Cancel()
			expansionTween:Destroy()
			expansionTween = nil
		end
		if chevronTween then
			chevronTween:Cancel()
			chevronTween:Destroy()
			chevronTween = nil
		end
	end
	local function setExpanded(nextOpen, instant)
		if control._destroyed then return end
		open = nextOpen
		stopExpansion()
		if open then optionArea.Visible = true end
		local goal = UDim2.new(1, 0, 0, 40 + (open and #options * 29 or 0))
		if instant then
			row.Size = goal
			chevron.Rotation = open and 180 or 0
			if not open then optionArea.Visible = false end
			reposition(self._window)
			return
		end
		chevronTween = TweenService:Create(chevron,
			TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Rotation = open and 180 or 0 })
		chevronTween:Play()
		local tween = TweenService:Create(row,
			TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = goal })
		expansionTween = tween
		expansionConnection = tween.Completed:Connect(function()
			if expansionTween ~= tween then return end
			expansionConnection:Disconnect()
			expansionConnection = nil
			expansionTween = nil
			tween:Destroy()
			if not open then optionArea.Visible = false end
			reposition(self._window)
		end)
		tween:Play()
	end
	local function redraw()
		for _, connection in ipairs(optionConnections) do connection:Disconnect() end
		table.clear(optionConnections)
		stopHoverTweens()
		for _, child in ipairs(optionArea:GetChildren()) do
			if child ~= optionLayout then child:Destroy() end
		end
		for index, option in ipairs(options) do
			local button = make("TextButton", {
				AutoButtonColor = false,
				BackgroundColor3 = colors.panel,
				BackgroundTransparency = 0.15,
				BorderSizePixel = 0,
				FontFace = regular,
				LayoutOrder = index,
				Size = UDim2.new(1, 0, 0, 29),
				Text = option,
				TextColor3 = colors.text,
				TextSize = 12,
			}, optionArea)
			round(button, 5)
			table.insert(optionConnections, button.MouseEnter:Connect(function()
				setHovered(button, true)
			end))
			table.insert(optionConnections, button.MouseLeave:Connect(function()
				setHovered(button, false)
			end))
			table.insert(optionConnections, button.MouseButton1Click:Connect(function()
				control:Set(option)
				if control._destroyed then return end
				setExpanded(false, false)
			end))
		end
		local height = #options * 29
		optionArea.Size = UDim2.new(1, -16, 0, height)
		if open then setExpanded(true, true) end
	end
	function control:Get() return value end
	function control:Set(nextValue, silent)
		if self._destroyed then return self end
		local chosen = tostring(nextValue or "")
		if not table.find(options, chosen) then return self end
		local changed = chosen ~= value
		value = chosen
		choice.Text = value
		choice.TextColor3 = colors.text
		if changed then
			if not silent then callback(config.Callback, value) end
			if self.Persist then queueSave(self._section._window) end
		end
		return self
	end
	function control:SetOptions(nextOptions)
		if self._destroyed then return self end
		options = {}
		if type(nextOptions) == "table" then
			for _, option in ipairs(nextOptions) do
				table.insert(options, tostring(option))
			end
		end
		redraw()
		if value == nil or not table.find(options, value) then
			value = nil
			choice.Text = "Select"
			choice.TextColor3 = colors.muted
		end
		reposition(self._section._window)
		return self
	end
	local oldDestroy = control.Destroy
	function control:Destroy()
		stopExpansion()
		stopHoverTweens()
		for _, connection in ipairs(optionConnections) do connection:Disconnect() end
		oldDestroy(self)
	end
	control:SetOptions(config.Options or {})
	initialize(control, savedValue(self, control, config.Default or options[1]))
	local function toggleDropdown()
		setExpanded(not open, false)
	end
	bind(control, choice.MouseButton1Click, toggleDropdown)
	bind(control, arrowButton.MouseButton1Click, toggleDropdown)
	return control
end

function Section:AddTextbox(config)
	config = config or {}
	local row = controlRow(self, 62)
	local label = textLabel(row, tostring(config.Text or "Textbox"), 11, colors.muted, medium)
	label.Position = UDim2.fromOffset(12, 5)
	label.Size = UDim2.new(1, -24, 0, 18)
	local input = make("TextBox", {
		BackgroundColor3 = colors.panel,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		FontFace = regular,
		PlaceholderColor3 = colors.muted,
		PlaceholderText = tostring(config.Placeholder or "Enter text"),
		Position = UDim2.fromOffset(12, 27),
		Size = UDim2.new(1, -24, 0, 26),
		Text = "",
		TextColor3 = colors.text,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	round(input, 5)
	make("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }, input)
	local control = newControl(self, config, row, "Textbox", true)
	local value = ""
	function control:Get() return value end
	function control:Set(nextValue, silent)
		if self._destroyed then return self end
		local chosen = tostring(nextValue or "")
		local changed = chosen ~= value
		value = chosen
		input.Text = value
		if changed then
			if not silent then callback(config.Callback, value) end
			if self.Persist then queueSave(self._section._window) end
		end
		return self
	end
	initialize(control, savedValue(self, control, config.Default or ""))
	bind(control, input.FocusLost, function()
		control:Set(input.Text)
	end)
	return control
end

function Section:AddLabel(config)
	config = type(config) == "table" and config or { Text = config }
	local row = controlRow(self, 32)
	local label = textLabel(row, tostring(config.Text or ""), 12, colors.muted, regular)
	label.Position = UDim2.fromOffset(12, 0)
	label.Size = UDim2.new(1, -24, 1, 0)
	local control = newControl(self, config, row, "Label", false)
	function control:SetText(value)
		if not self._destroyed then label.Text = tostring(value) end
		return self
	end
	return control
end

function Section:Destroy()
	if self._destroyed then return end
	self._destroyed = true
	for index = #self._controls, 1, -1 do
		self._controls[index]:Destroy()
	end
	self._root:Destroy()
	remove(self._window._sections, self)
	if self._tab then remove(self._tab._sections, self) end
	reposition(self._window)
end

local function createSection(window, name, tab)
	if window._destroyed or (tab and tab._destroyed) then return nil end
	window._sectionSerial += 1
	local index = window._sectionSerial
	local root = make("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = index,
		Size = UDim2.new(1, 0, 0, 0),
	}, (not tab or tab == window._activeTab) and window._body or nil)
	make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, root)
	local heading = textLabel(root, tostring(name or "Section"), 11, colors.muted, semibold)
	heading.LayoutOrder = 1
	heading.Size = UDim2.new(1, 0, 0, 26)
	heading.Position = UDim2.fromOffset(3, 0)
	local surface = make("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = colors.surface,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
	}, root)
	round(surface, 8)
	make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, surface)
	local section = setmetatable({
		_window = window,
		_tab = tab,
		_root = root,
		_surface = surface,
		_index = index,
		_count = 0,
		_controls = {},
		_destroyed = false,
	}, Section)
	table.insert(window._sections, section)
	if tab then table.insert(tab._sections, section) end
	reposition(window)
	return section
end

function Window:AddSection(name)
	return createSection(self, name, self._activeTab)
end

function Tab:AddSection(name)
	if self._destroyed or self._window._destroyed then return nil end
	return createSection(self._window, name, self)
end

local function stopTabMotion(tab)
	if not tab._motionTweens then return end
	for _, tween in ipairs(tab._motionTweens) do
		tween:Cancel()
		tween:Destroy()
	end
	tab._motionTweens = nil
end

function Tab:Select()
	local window = self._window
	if self._destroyed or window._destroyed or window._activeTab == self then return self end
	window._activeTab = self
	for _, section in ipairs(window._sections) do
		local parent = section._tab == self and window._body or nil
		if section._root.Parent ~= parent then section._root.Parent = parent end
	end
	for _, tab in ipairs(window._tabs) do
		local active = tab == self
		stopTabMotion(tab)
		local labelTween = TweenService:Create(tab._label, TweenInfo.new(0.22, Enum.EasingStyle.Quart), {
			TextColor3 = active and colors.title or colors.muted,
		})
		local underlineTween = TweenService:Create(tab._underline, TweenInfo.new(0.22, Enum.EasingStyle.Quart), {
			BackgroundTransparency = active and 0 or 1,
		})
		tab._motionTweens = { labelTween, underlineTween }
		labelTween:Play()
		underlineTween:Play()
	end
	window._body.CanvasPosition = Vector2.new(0, 0)
	reposition(window)
	startBodyMotion(window)
	task.defer(function()
		if not window._destroyed and window._activeTab == self then reposition(window) end
	end)
	return self
end

function Tab:Destroy()
	if self._destroyed then return end
	self._destroyed = true
	stopTabMotion(self)
	local window = self._window
	for index = #self._sections, 1, -1 do self._sections[index]:Destroy() end
	for _, connection in ipairs(self._connections) do
		pcall(function() connection:Disconnect() end)
	end
	self._button:Destroy()
	window._tabsById[self.Id] = nil
	remove(window._tabs, self)
	if window._activeTab == self then
		window._activeTab = nil
		if not window._destroyed and window._tabs[1] then window._tabs[1]:Select() end
	end
	if not window._destroyed then
		window._tabStrip.Visible = #window._tabs > 0
		reposition(window)
	end
end

local function createTab(window, config)
	window._tabSerial += 1
	local text = tostring(config.Text or config.Title or "Tab")
	local id = tostring(config.Id or (cleanId(text) .. "_" .. window._tabSerial))
	if window._tabsById[id] then error("Duplicate tab Id: " .. id, 3) end
	local mode, value = resolveIcon(config.Icon)
	local hasIcon = mode ~= nil and value ~= nil and value ~= ""
	local width = math.clamp(28 + #text * 7 + (hasIcon and 18 or 0), 65, 122)
	local button = make("TextButton", {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		LayoutOrder = window._tabSerial,
		Size = UDim2.fromOffset(width, 34),
		Text = "",
	}, window._tabStrip)
	local label = textLabel(button, text, 12, colors.muted, medium)
	label.Position = UDim2.fromOffset(hasIcon and 22 or 5, 0)
	label.Size = UDim2.new(1, hasIcon and -25 or -10, 1, -2)
	label.TextXAlignment = hasIcon and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
	if hasIcon then
		if mode == "Image" then
			make("ImageLabel", {
				BackgroundTransparency = 1,
				Image = value,
				Position = UDim2.fromOffset(6, 9),
				Size = UDim2.fromOffset(15, 15),
			}, button)
		else
			local glyph = textLabel(button, value, 13, colors.muted, medium)
			glyph.Position = UDim2.fromOffset(5, 0)
			glyph.Size = UDim2.fromOffset(16, 32)
			glyph.TextXAlignment = Enum.TextXAlignment.Center
		end
	end
	local underline = make("Frame", {
		BackgroundColor3 = colors.title,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 5, 1, -2),
		Size = UDim2.new(1, -10, 0, 2),
	}, button)
	local tab = setmetatable({
		Id = id,
		Text = text,
		_window = window,
		_button = button,
		_label = label,
		_underline = underline,
		_sections = {},
		_connections = {},
		_destroyed = false,
	}, Tab)
	window._tabsById[id] = tab
	table.insert(window._tabs, tab)
	bind(tab, button.MouseButton1Click, function() tab:Select() end)
	window._tabStrip.Visible = true
	reposition(window)
	return tab
end

function Window:AddTab(spec)
	if self._destroyed then return nil end
	local config = type(spec) == "table" and spec or { Text = spec }
	if #self._tabs == 0 and #self._sections > 0 then
		local main = createTab(self, { Id = "__topbarhub_main", Text = "Main" })
		for _, section in ipairs(self._sections) do
			section._tab = main
			table.insert(main._sections, section)
		end
		main:Select()
	end
	local tab = createTab(self, config)
	if not self._activeTab then tab:Select() end
	return tab
end

function Library:CreateWindow(options)
	if self._disposed then
		return nil, "library unloaded"
	end
	options = options or {}
	local id = tostring(options.Id or "top_bar_hub")
	if self._windows[id] then
		self._windows[id]:Destroy()
	end
	local Icon, iconError = ensureIcon()
	if not Icon then
		return nil, tostring(iconError or "TopbarPlus unavailable")
	end
	local gui = make("ScreenGui", {
		Name = "TopBarHub_" .. cleanId(id),
		DisplayOrder = 100000,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, nil)
	if not parentGui(gui) then
		gui:Destroy()
		if not next(self._windows) then shutdownIcon() end
		return nil, "could not parent ScreenGui"
	end
	local panel = make("Frame", {
		BackgroundColor3 = colors.panel,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(48, 50),
		Size = UDim2.fromOffset(310, 0),
		Visible = false,
		ZIndex = 20,
	}, gui)
	round(panel, 10)
	make("UIStroke", { Color = colors.border, Transparency = 0.3, Thickness = 1 }, panel)
	local header = make("Frame", {
		Active = true,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 46),
	}, panel)
	local grip = make("Frame", {
		BackgroundColor3 = colors.muted,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(13, 15),
		Size = UDim2.fromOffset(2, 17),
	}, header)
	round(grip, 1)
	local title = textLabel(header, tostring(options.Title or "Top Bar Hub"), 14, colors.title, semibold)
	title.Position = UDim2.fromOffset(23, 0)
	title.Size = UDim2.new(1, -67, 1, 0)
	local close = make("TextButton", {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		FontFace = regular,
		Position = UDim2.new(1, -38, 0, 7),
		Size = UDim2.fromOffset(30, 30),
		Text = "×",
		TextColor3 = colors.muted,
		TextSize = 18,
	}, header)
	make("Frame", {
		BackgroundColor3 = colors.border,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 45),
		Size = UDim2.new(1, 0, 0, 1),
	}, panel)
	local tabStrip = make("ScrollingFrame", {
		Active = true,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		Position = UDim2.fromOffset(8, 46),
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		Size = UDim2.new(1, -16, 0, 36),
		Visible = false,
	}, panel)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, tabStrip)
	local body = make("ScrollingFrame", {
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		Position = UDim2.fromOffset(8, 50),
		ScrollBarImageColor3 = colors.border,
		ScrollBarThickness = 2,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Size = UDim2.new(1, -16, 1, -54),
	}, panel)
	make("UIPadding", { PaddingBottom = UDim.new(0, 4), PaddingRight = UDim.new(0, 3) }, body)
	local listLayout = make("UIListLayout", {
		Padding = UDim.new(0, 7),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, body)
	self._order += 1
	local createdIcon
	local iconOk, iconOrErr = pcall(function()
		local icon = Icon.new()
		createdIcon = icon
		icon:modifyTheme({ "IconButton", "BackgroundColor3", colors.panel })
		icon:modifyTheme({ "IconButton", "BackgroundTransparency", 0.08 })
		icon:setName(tostring(options.Title or "Top Bar Hub"))
		icon:align("Left")
		icon:setOrder(1000 + self._order)
		local keybind = options.Keybind
		if type(keybind) == "string" then keybind = Enum.KeyCode[keybind] end
		if typeof(keybind) ~= "EnumItem" then keybind = Enum.KeyCode.RightShift end
		icon:bindToggleKey(keybind)
		return icon
	end)
	if not iconOk then
		gui:Destroy()
		if createdIcon then pcall(function() createdIcon:destroy() end) end
		if not next(self._windows) then shutdownIcon() end
		return nil, tostring(iconOrErr)
	end
	local window = setmetatable({
		Id = id,
		ConfigFile = type(options.ConfigFile) == "string" and options.ConfigFile or ("top_bar_hub_" .. cleanId(id) .. ".json"),
		_gui = gui,
		_icon = iconOrErr,
		_panel = panel,
		_header = header,
		_title = title,
		_tabStrip = tabStrip,
		_body = body,
		_listLayout = listLayout,
		_open = false,
		_destroyed = false,
		_loading = false,
		_position = nil,
		_savedValues = {},
		_controls = {},
		_sections = {},
		_tabs = {},
		_tabsById = {},
		_activeTab = nil,
		_tabSerial = 0,
		_sectionSerial = 0,
		_connections = {},
		_panelWidth = 310,
		_panelHeight = 106,
		_dragging = false,
	}, Window)
	self._windows[id] = window
	window:SetIcon(options.Icon or ICON_SPEC or { mode = "Text", value = "H" })
	window:LoadConfig()
	bind(window, iconOrErr.selected, function() animate(window, true) end)
	bind(window, iconOrErr.deselected, function() animate(window, false) end)
	bind(window, close.MouseButton1Click, function() window:Hide() end)
	bind(window, listLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function() reposition(window) end)
	local dragging = false
	local startPoint
	local startPosition
	local touchInput
	local function beginDrag(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		local x = input.Position.X
		if x >= close.AbsolutePosition.X and x <= close.AbsolutePosition.X + close.AbsoluteSize.X then return end
		dragging = true
		window._dragging = true
		startPoint = input.Position
		startPosition = panel.Position
		touchInput = input.UserInputType == Enum.UserInputType.Touch and input or nil
	end
	bind(window, header.InputBegan, beginDrag)
	bind(window, title.InputBegan, beginDrag)
	bind(window, grip.InputBegan, beginDrag)
	bind(window, UserInputService.InputChanged, function(input)
		if not dragging or not startPoint then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input ~= touchInput then return end
		local viewport = getViewport()
		local maxX, minY, maxY = positionBounds(viewport, window._panelWidth, window._panelHeight)
		local x = startPosition.X.Offset + input.Position.X - startPoint.X
		local y = startPosition.Y.Offset + input.Position.Y - startPoint.Y
		x = math.clamp(x, 8, maxX)
		y = math.clamp(y, minY, maxY)
		panel.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
	end)
	bind(window, UserInputService.InputEnded, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input == touchInput) then
			dragging = false
			window._dragging = false
			touchInput = nil
			rememberPosition(window)
			reposition(window)
			queueSave(window)
		end
	end)
	local cameraConnection
	local function resizeWindow()
		reposition(window)
		if window._toastHost then
			local viewport = getViewport()
			window._toastHost.Size = UDim2.fromOffset(
				math.max(1, math.min(296, viewport.X - 32)),
				math.max(1, viewport.Y - 80)
			)
		end
	end
	local function watchCamera()
		if cameraConnection then cameraConnection:Disconnect() end
		local camera = Workspace.CurrentCamera
		if camera then
			cameraConnection = bind(window, camera:GetPropertyChangedSignal("ViewportSize"), resizeWindow)
		end
		resizeWindow()
	end
	bind(window, Workspace:GetPropertyChangedSignal("CurrentCamera"), watchCamera)
	local insetOk, insetSignal = pcall(function()
		return GuiService:GetPropertyChangedSignal("TopbarInset")
	end)
	if insetOk then bind(window, insetSignal, function() reposition(window) end) end
	local widget = iconOrErr.widget
	if widget then
		bind(window, widget:GetPropertyChangedSignal("AbsolutePosition"), function()
			if not window._position then reposition(window) end
		end)
		bind(window, widget:GetPropertyChangedSignal("AbsoluteSize"), function()
			if not window._position then reposition(window) end
		end)
	end
	watchCamera()
	return window
end

function Library:UnloadAll()
	if self._disposed then return end
	self._disposed = true
	local windows = {}
	for _, window in pairs(self._windows) do table.insert(windows, window) end
	for _, window in ipairs(windows) do window:Destroy() end
	shutdownIcon()
	if environment.__TopBarHubLibrary == self then
		environment.__TopBarHubLibrary = nil
	end
end

function Library:IsAlive()
	return not self._disposed
end

environment.__TopBarHubLibrary = Library

return Library
