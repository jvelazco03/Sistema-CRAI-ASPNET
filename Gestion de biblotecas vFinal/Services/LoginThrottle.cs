using System;
using System.Collections.Generic;
using System.Linq;

namespace Gestion_de_Biblioteca.Services
{
    // Bounded single-worker limiter. A distributed deployment needs shared counters.
    public sealed class LoginThrottle
    {
        private readonly Func<DateTime> utcNow;
        public LoginThrottle(Func<DateTime> utcNow)
        {
            if (utcNow == null) throw new ArgumentNullException("utcNow");
            this.utcNow = utcNow;
        }
        private sealed class Bucket { public DateTime Expires; public int Count; }
        private readonly object Gate = new object();
        private readonly Dictionary<string,Bucket> Counters = new Dictionary<string,Bucket>(StringComparer.Ordinal);
        private static readonly TimeSpan Window = TimeSpan.FromMinutes(15);
        private static string Account(string name) { return "account:" + (name ?? "").Trim().ToUpperInvariant(); }
        private static string Origin(string address) { return "origin:" + (address ?? "unknown"); }
        private Bucket Get(string key, DateTime now)
        {
            Bucket b;
            if (!Counters.TryGetValue(key, out b) || b.Expires <= now)
                Counters[key] = b = new Bucket { Expires = now.Add(Window) };
            return b;
        }
        public bool TryAcquire(string name, string address)
        {
            lock (Gate)
            {
                DateTime now = utcNow();
                if (Counters.Count >= 4094)
                    foreach (string key in Counters.Where(x => x.Value.Expires <= now).Select(x => x.Key).ToList()) Counters.Remove(key);
                if (Counters.Count >= 4094) return false; // fail closed until a bucket expires
                var account = Get(Account(name), now);
                var origin = Get(Origin(address), now);
                if (account.Count >= 5 || origin.Count >= 40) return false;
                account.Count++; origin.Count++;
                return true;
            }
        }
        public void Success(string name)
        {
            lock (Gate) Counters.Remove(Account(name));
        }
    }
}
