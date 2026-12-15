using FishingFirm.Services.Pricing;

namespace FishingFirm.Services;

public record SaleItem(string Species, decimal PricePerKg, decimal WeightKg);

public record BuyerInfo(string Name, string Inn, string City, string Address)
{
    public string FormatHeader() =>
        $"Покупатель: {Name} (ИНН {Inn})\nАдрес: {City}, {Address}\n";
}

public class SaleProcessor
{
    private readonly BuyerInfo _buyer;
    private readonly IPricingStrategy _pricing;
    private readonly List<SaleItem> _items;

    public SaleProcessor(BuyerInfo buyer, IPricingStrategy pricing, List<SaleItem> items)
        => (_buyer, _pricing, _items) = (buyer, pricing, items);

    public decimal CalculateTotal()
    {
        decimal baseSum = _items.Sum(i => i.PricePerKg * i.WeightKg);
        decimal weight = _items.Sum(i => i.WeightKg);
        return Math.Round(_pricing.Apply(baseSum, weight), 2); // округление до копеек
    }

    public string BuildInvoice()
    {
        decimal weight = _items.Sum(i => i.WeightKg);
        return $"НАКЛАДНАЯ ИС «УЛОВ»\n{_buyer.FormatHeader()}" +
               $"Вес: {weight} кг | Итого: {CalculateTotal()} руб.\n";
    }
}
