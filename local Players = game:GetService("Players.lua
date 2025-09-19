local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local plr = Players.LocalPlayer
local char = plr.Character or plr.CharacterAdded:Wait()
local torso = char:WaitForChild("Torso")
local rightArm = char:WaitForChild("Right Arm")
local rightShoulder = torso:WaitForChild("Right Shoulder") -- Motor6D
local backpack = plr:WaitForChild("Backpack")

-- SETTINGS
local MoveSpeed = 500        -- how fast arm moves
local BobHeight = 0.5      -- bobbing height
local BobSpeed = 3         -- bobbing speed
local ForwardDistancespeed = 5 -- default distance in front of torso
local RotateSpeed = 0
1      -- rotation speed
local SquareSize = Vector3.new(6, 6, 6) -- tool handle square size

-- Mouse + arm target
local mouse = plr:GetMouse()
local targetPosition = torso.Position + torso.CFrame.LookVector * ForwardDistance
local defaultC0 = rightShoulder.C0
local movingToTarget = true
local startTime = tick()

-- Modify tool handle into big square
local function modifyTool(tool)
	local handle = tool:FindFirstChild("Handle")
    	if handle and handle:IsA("BasePart") then
        		handle.Size = SquareSize
                		handle.Shape = Enum.PartType.Block
                        		handle.Massless = true
                                	end
                                    end

                                    -- Detect tool equips
                                    char.ChildAdded:Connect(function(child)
                                    	if child:IsA("Tool") then
                                        		modifyTool(child)
                                                	end
                                                    end)
                                                    backpack.ChildAdded:Connect(function(child)
                                                    	if child:IsA("Tool") then
                                                        		child.Equipped:Connect(function()
                                                                			modifyTool(child)
                                                                            		end)
                                                                                    	end
                                                                                        end)

                                                                                        -- Update target when player clicks/taps
                                                                                        UserInputService.InputBegan:Connect(function(input, gameProcessed)
                                                                                        	if gameProcessed then return end
                                                                                            	if input.UserInputType == Enum.UserInputType.MouseButton1
                                                                                                	or input.UserInputType == Enum.UserInputType.MouseButton2
                                                                                                    	or input.UserInputType == Enum.UserInputType.MouseButton3
                                                                                                        	or input.UserInputType == Enum.UserInputType.Touch then
                                                                                                            		targetPosition = mouse.Hit.Position
                                                                                                                    		movingToTarget = true
                                                                                                                            	end
                                                                                                                                end)

                                                                                                                                -- Arm animation
                                                                                                                                RunService.RenderStepped:Connect(function(dt)
                                                                                                                                	local t = tick() - startTime
                                                                                                                                    
                                                                                                                                    	local torsoCFrame = torso.CFrame
                                                                                                                                        	local defaultPos = torsoCFrame:PointToObjectSpace(torso.Position + torso.CFrame.LookVector * ForwardDistance)
                                                                                                                                            	local targetLocal = torsoCFrame:PointToObjectSpace(targetPosition)
                                                                                                                                                
                                                                                                                                                	local goalPos = movingToTarget and targetLocal or defaultPos
                                                                                                                                                    	local currentPos = rightShoulder.C0.Position
                                                                                                                                                        	local newPos = currentPos:Lerp(goalPos, math.clamp(MoveSpeed * dt, 0, 1))
                                                                                                                                                            
                                                                                                                                                            	-- Switch direction when close
                                                                                                                                                                	if (newPos - goalPos).Magnitude < 0.1 then
                                                                                                                                                                    		movingToTarget = not movingToTarget
                                                                                                                                                                            	end
                                                                                                                                                                                
                                                                                                                                                                                	-- Bobbing
                                                                                                                                                                                    	local bobOffset = Vector3.new(0, math.sin(t * BobSpeed) * BobHeight, 0)
                                                                                                                                                                                        
                                                                                                                                                                                        	-- Rotation
                                                                                                                                                                                            	local rotation = CFrame.Angles(0, t * RotateSpeed, math.sin(t * 1.5) * 0.1)
                                                                                                                                                                                                
                                                                                                                                                                                                	-- Apply final arm offset
                                                                                                                                                                                                    	rightShoulder.C0 = CFrame.new(newPos + bobOffset) * rotation * CFrame.new(defaultC0.Position)
                                                                                                                                                                                                        end)