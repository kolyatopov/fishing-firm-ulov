namespace FishingFirm.Services.Pricing;

public interface IPricingStrategy
{
    decimal Apply(decimal baseSum, decimal totalWeightKg);
}

public class RetailPricing : IPricingStrategy
{
    private const decimal SmallWholesaleKg = 100m;
    private const decimal RetailDiscountRate = 0.97m;

    public decimal Apply(decimal baseSum, decimal totalWeightKg) =>
        totalWeightKg >= SmallWholesaleKg ? baseSum * RetailDiscountRate : baseSum;
}

public class WholesalePricing : IPricingStrategy
{
    private const decimal WholesaleThresholdKg = 500m;
    private const decimal WholesaleDiscountRate = 0.92m;

    public decimal Apply(decimal baseSum, decimal totalWeightKg) =>
        totalWeightKg >= WholesaleThresholdKg ? baseSum * WholesaleDiscountRate : baseSum;
}

public class VipPricing : IPricingStrategy
{
    private const decimal VipDiscountRate = 0.88m;

    public decimal Apply(decimal baseSum, decimal totalWeightKg) => baseSum * VipDiscountRate;
}
