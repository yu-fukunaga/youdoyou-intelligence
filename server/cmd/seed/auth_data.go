package main

// seedUserID is the user who owns the seeded user-scoped collections.
const seedUserID = "demo-user-001"

var authUserSeeds = []SeedAuthUser{
	{
		UID:         seedUserID,
		Email:       "test@example.com",
		Password:    "password",
		DisplayName: "Test User",
		PhotoURL:    "https://mockmind-api.uifaces.co/content/human/80.jpg",
	},
}
