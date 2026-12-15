using Moq;
using Xunit;
using FishingFirm.Services;
using FishingFirm.Services.Pricing;
using FishingFirm.Services.Quotas;

namespace FishingFirm.Tests;

public class SaleProcessorTests
{
    private readonly BuyerInfo _buyer = new("ООО ВолгаРыба", "7325012345", "Ульяновск", "Портовая, 5");

    [Fact]
    public void CalculateTotal_EmptyItems_ReturnsZero()
    {
        var proc = new SaleProcessor(_buyer, new RetailPricing(), new());
        Assert.Equal(0m, proc.CalculateTotal());
    }

    [Theory]
    [InlineData(50, 300, 15000.00)]
    [InlineData(100, 300, 29100.00)]
    [InlineData(250, 200, 48500.00)]
    public void CalculateTotal_Retail_MatchesExpected(decimal kg, decimal price, decimal expected)
    {
        var items = new List<SaleItem> { new("Судак", price, kg) };
        var proc = new SaleProcessor(_buyer, new RetailPricing(), items);
        Assert.Equal(expected, proc.CalculateTotal());
    }

    [Fact]
    public void RegisterCatch_ExceedsQuota_NotifiesObserverOnce()
    {
        var mockObserver = new Mock<IQuotaObserver>();
        var monitor = new QuotaMonitor(limitKg: 1000m);
        monitor.Attach(mockObserver.Object);

        monitor.RegisterCatch("Треска", 1200m);

        mockObserver.Verify(
            o => o.OnQuotaExceeded(It.Is<QuotaEvent>(e => e.Species == "Треска" && e.CurrentKg == 1200m)),
            Times.Once);
    }
}
