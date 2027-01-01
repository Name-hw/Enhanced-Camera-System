local ECS = {}

--- Services ---

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local TweenService = game:GetService("TweenService")

--- Constants ---

local Player = Players.LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local DefaultFieldOfView = 70
local CameraTweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut) --Feel free to edit your desired tween style or adding more styles as you like
local MouseSensitivity = UserInputService.MouseDeltaSensitivity

--- States ---

local isAligned = false --To define the state when the character facing forward as the camera angle
local isSteppedIn = false --To define the state when moveing camera without right-clicking

--- Functions ---

function ECS:MouseIcon(Status) --To toggle mouse icon

	UserInputService.MouseIconEnabled = Status

end

function ECS:MouseLock(Status) --To toggle moving-camera-without-right-clicking mode as well as locking mouse at center of screen

	isSteppedIn = Status

end

function ECS:Alignment(Status) --To toggle character alignment to the camera
	isAligned = Status
	Player:SetAttribute("isShiftLocked", Status) -- 회전은 wallstick이 처리
end

function ECS:CameraMode(Mode) --To toggle different camera modes

	if Mode == "Aim" then

		local Character = Player.Character
		local Humanoid = Character:WaitForChild("Humanoid")

		local FieldOfView = {FieldOfView = DefaultFieldOfView - 20} --Edit the amount of FOV that you would like to substract to achieve zoom effect
		local CameraOffset = {CameraOffset = Vector3.new(2, 1, 0)} --Edit your desired camera offset

		local TweenFieldOfView = TweenService:Create(CurrentCamera, CameraTweenInfo, FieldOfView)
		local TweenCameraOffset = TweenService:Create(Humanoid, CameraTweenInfo, CameraOffset)

		TweenFieldOfView:Play()
		TweenCameraOffset:Play()
		
		UserInputService.MouseDeltaSensitivity = MouseSensitivity / 2 --Edit the amount you would like to lower the mouse sensitivity

	end

	if Mode == "FirstPerson" then

		if Player.CameraMode == Enum.CameraMode.Classic then --To achieve first person camera			
			Player.CameraMode = Enum.CameraMode.LockFirstPerson			
		end

	end

	if Mode == "Scope" then

		local FieldOfView = {FieldOfView = DefaultFieldOfView - 50} --Edit the amount of FOV that you would like to substract to achieve zoom effect

		local TweenFieldOfView = TweenService:Create(CurrentCamera, CameraTweenInfo, FieldOfView)

		if Player.CameraMode == Enum.CameraMode.Classic then --To achieve first person camera			
			Player.CameraMode = Enum.CameraMode.LockFirstPerson			
		end

		TweenFieldOfView:Play()
		
		UserInputService.MouseDeltaSensitivity = MouseSensitivity / 5 --Edit the amount you would like to lower the mouse sensitivity

	end

	if Mode == "Reset" then

		local Character = Player.Character
		local Humanoid = Character:WaitForChild("Humanoid")

		local FieldOfView = {FieldOfView = DefaultFieldOfView} --To reset FOV
		local CameraOffset = {CameraOffset = Vector3.new(0, 0, 0)} --To reset camera offset

		local TweenFieldOfView = TweenService:Create(CurrentCamera, CameraTweenInfo, FieldOfView)
		local TweenCameraOffset = TweenService:Create(Humanoid, CameraTweenInfo, CameraOffset)

		if Player.CameraMode == Enum.CameraMode.LockFirstPerson then --To reset camera mode			
			Player.CameraMode = Enum.CameraMode.Classic			
		end

		TweenFieldOfView:Play()
		TweenCameraOffset:Play()
		
		UserInputService.MouseDeltaSensitivity = MouseSensitivity --To reset mouse sensitivity

	end

end

function ECS.Enable()
	local function onCharacterAdded(character)
		local Humanoid = character:WaitForChild("Humanoid")
		Humanoid.CameraOffset = Vector3.new(2, 1, 0)
		ECS:Alignment(true)
		ECS:MouseLock(true)
	end

	Player.CharacterAdded:Connect(onCharacterAdded)
	if Player.Character then
		onCharacterAdded(Player.Character)
	end
end

return ECS
