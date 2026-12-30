-- Vault: Vault creation utilities

local Vault = {}

function Vault.create()
	-- Create vault floor
	local vaultFloor = Instance.new("Part")
	vaultFloor.Name = "VaultFloor"
	vaultFloor.Anchored = true
	vaultFloor.CanCollide = true
	vaultFloor.Size = Vector3.new(8, 1, 8)
	vaultFloor.CFrame = CFrame.new(0, 0, 0)
	vaultFloor.Color = Color3.fromRGB(100, 100, 100)
	vaultFloor.Material = Enum.Material.Metal
	vaultFloor.Parent = workspace
end

return Vault
