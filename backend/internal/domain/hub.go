package domain

// NormalizeHubID приводит короткие имена хабов из мобильного приложения к ID справочника.
// Пустая строка означает «все хабы».
func NormalizeHubID(id string) string {
	switch id {
	case "all":
		return ""
	case "wb", "wb_abakan":
		return "wb_abakanskaya"
	case "fulfillment":
		return "fulfillment_alamedin"
	default:
		return id
	}
}

type HubType string

const (
	HubTypeMarketplace HubType = "marketplace"
	HubTypeMarket      HubType = "market"
	HubTypeCargoHub    HubType = "cargo_hub"
)

type DestinationHub struct {
	ID             string  `json:"id"`
	Name           string  `json:"name"`
	ShortName      string  `json:"short_name"`
	Address        string  `json:"address"`
	HubType        HubType `json:"hub_type"`
	Latitude       float64 `json:"latitude"`
	Longitude      float64 `json:"longitude"`
	OperatingHours string  `json:"operating_hours"`
	CutoffTime     string  `json:"cutoff_time"`
}

type PickupZone struct {
	ID               string  `json:"id"`
	Name             string  `json:"name"`
	District         string  `json:"district"`
	EstimatedMinutes int     `json:"estimated_minutes"`
	ActiveWorkshops  int     `json:"active_workshops"`
	Latitude         float64 `json:"latitude"`
	Longitude        float64 `json:"longitude"`
}
