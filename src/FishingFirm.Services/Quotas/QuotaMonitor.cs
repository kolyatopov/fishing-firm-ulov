namespace FishingFirm.Services.Quotas;

public record QuotaEvent(string Species, decimal CurrentKg, decimal LimitKg);

public interface IQuotaObserver
{
    void OnQuotaExceeded(QuotaEvent ev);
}

public class DispatcherAlertObserver : IQuotaObserver
{
    public List<string> Alerts { get; } = new();

    public void OnQuotaExceeded(QuotaEvent ev) =>
        Alerts.Add($"ВНИМАНИЕ: квота по «{ev.Species}» превышена ({ev.CurrentKg}/{ev.LimitKg} кг)");
}

public class QuotaMonitor
{
    private readonly List<IQuotaObserver> _observers = new();
    private readonly decimal _limitKg;
    private decimal _accumulatedKg;

    public QuotaMonitor(decimal limitKg) => _limitKg = limitKg;
    public void Attach(IQuotaObserver observer) => _observers.Add(observer);

    public string RegisterCatch(string species, decimal weightKg)
    {
        if (weightKg <= 0) throw new ArgumentException("Вес улова должен быть положительным");
        _accumulatedKg += weightKg;
        if (_accumulatedKg > _limitKg)
        {
            foreach (var obs in _observers)
                obs.OnQuotaExceeded(new QuotaEvent(species, _accumulatedKg, _limitKg));
            return "EXCEEDED";
        }
        return _accumulatedKg >= _limitKg * 0.85m ? "WARN" : "OK";
    }
}
