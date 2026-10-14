package service

import (
	"kubik.kg/backend/internal/domain"
)

type PricingService struct {
	wholePorterPriceSom int
}

func NewPricingService() *PricingService {
	return &PricingService{
		wholePorterPriceSom: 1300,
	}
}

type PriceCalculation struct {
	TotalPriceSom       int `json:"total_price_som"`
	WholePorterPriceSom int `json:"whole_porter_price_som"`
	SavedSom            int `json:"saved_som"`
	SavingsPercent      int `json:"savings_percent"`
}

// CalculatePrice calculates volume discounts:
// 1st slot: full base price (450 for B1/B2, 500 for C1/C2)
// 2nd slot: base price - 50 som
// 3rd+ slot: base price - 100 som
func (s *PricingService) CalculatePrice(slots []domain.CargoSlot) PriceCalculation {
	if len(slots) == 0 {
		return PriceCalculation{
			WholePorterPriceSom: s.wholePorterPriceSom,
		}
	}

	total := 0
	for i, slot := range slots {
		discount := 0
		if i == 1 {
			discount = 50
		} else if i >= 2 {
			discount = 100
		}

		price := slot.BasePriceSom - discount
		if price < 200 {
			price = 200
		}
		total += price
	}

	saved := s.wholePorterPriceSom - total
	if saved < 0 {
		saved = 0
	}

	percent := 0
	if s.wholePorterPriceSom > 0 && total > 0 {
		percent = int(float64(saved) / float64(s.wholePorterPriceSom) * 100)
	}

	return PriceCalculation{
		TotalPriceSom:       total,
		WholePorterPriceSom: s.wholePorterPriceSom,
		SavedSom:            saved,
		SavingsPercent:      percent,
	}
}
