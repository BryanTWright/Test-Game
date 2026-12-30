-- Roles: Crew role definitions

return {
	Crew = {
		medic = {
			name = "Medic",
			description = "Heals the crew",
			color = Color3.fromRGB(255, 255, 255),
		},
		scout = {
			name = "Scout",
			description = "Explores ahead",
			color = Color3.fromRGB(135, 206, 235),
		},
		engineer = {
			name = "Engineer",
			description = "Repairs systems",
			color = Color3.fromRGB(255, 165, 0),
		},
	},
	
	Hybrid = {
		name = "Explorer",
		description = "Both scout and engineer",
		color = Color3.fromRGB(128, 0, 128),
	},
	
	Impostor = {
		name = "Impostor",
		description = "Sabotages the crew",
		color = Color3.fromRGB(255, 0, 0),
	},
}
