using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;
using Dominio.Dominio;
using Dominio.Dominio.DTO;
using Gestion_de_Biblioteca.Services;
using Gestion_de_Biblioteca.Models;

public static class RulesCheck
{
    private static void Check(bool ok) { if (!ok) throw new InvalidOperationException("Rule check failed"); }
    public static int Main()
    {
        var book = new Libro { CodigoLibro="TEST001", Titulo="Fixture", ISBN="TEST", CodigoEditorial=1, Precio=12.34m, Stock=3 };
        Check(LibroRules.IsValid(book));
        book.Precio=12.345m; Check(!LibroRules.IsValid(book)); book.Precio=12.34m;
        book.Stock=-1; Check(!LibroRules.IsValid(book)); book.Stock=3;
        Check(!LibroRules.IsValid(null));
        Check(!CartRules.ValidRequest("TOOLONG1",1) && !CartRules.ValidRequest("TEST001",0) && !CartRules.ValidRequest("TEST001",10001));
        var cart = new List<CarritoDTO>();
        Check(CartRules.Add(cart, null, 1) == CartAddResult.NotFound && cart.Count == 0);
        Check(CartRules.Add(cart, book, 1) == CartAddResult.Added);
        Check(cart.Count == 1 && cart[0].Precio == 12.34m && cart[0].Cantidad == 1);
        book.CodigoLibro="test001"; book.Precio=13m;
        Check(CartRules.Add(cart, book, 2) == CartAddResult.Added);
        Check(cart.Count == 1 && cart[0].Cantidad == 3 && cart[0].Precio == 13m);
        Check(CartRules.Add(cart, book, 1) == CartAddResult.Invalid && cart[0].Cantidad == 3);
        book.Stock=20000;
        Check(CartRules.Add(cart, book, 10000) == CartAddResult.Invalid && cart[0].Cantidad == 3);
        Console.WriteLine("CRAI_EVIDENCE T18_DOMAIN_RULES=PASS");

        DateTime now = new DateTime(2026,1,1,0,0,0,DateTimeKind.Utc);
        var throttle = new LoginThrottle(() => now);
        for (int i=0; i<5; i++) Check(throttle.TryAcquire(" Account ", "origin"));
        Check(!throttle.TryAcquire("account","different"));
        now=now.AddMinutes(14); Check(!throttle.TryAcquire("ACCOUNT","origin"));
        now=now.AddMinutes(1); Check(throttle.TryAcquire("ACCOUNT","origin"));
        throttle.Success("account");
        for (int i=0;i<5;i++) Check(throttle.TryAcquire("account","origin"));
        Check(!throttle.TryAcquire("account","origin"));
        var origins = new LoginThrottle(() => now);
        for(int i=0;i<40;i++) { Check(origins.TryAcquire("fixture"+i,"same")); origins.Success("fixture"+i); }
        Check(!origins.TryAcquire("new","same"));
        Check(origins.TryAcquire("new","other"));
        now=now.AddMinutes(15); Check(origins.TryAcquire("new","same"));
        Console.WriteLine("CRAI_EVIDENCE T18_THROTTLE_CLOCK_ORIGIN=PASS");

        var parallel = new LoginThrottle(() => now);
        int accepted = 0;
        Parallel.For(0, 64, i => { if (parallel.TryAcquire("same", "origin"+i)) Interlocked.Increment(ref accepted); });
        Check(accepted == 5);
        var bound = new LoginThrottle(() => now);
        for (int i=0;i<2047;i++) Check(bound.TryAcquire("account"+i,"origin"+i));
        Check(!bound.TryAcquire("new","new"));
        now=now.AddMinutes(15); Check(bound.TryAcquire("new","new"));
        Console.WriteLine("CRAI_EVIDENCE T19_THROTTLE_CAPACITY_CONCURRENCY=PASS");

        var flash = FlashMessage.Error("<script>fixture</script>");
        Check(flash.Text == "<script>fixture</script>" && flash.CssClass == "alert-danger");
        Console.WriteLine("CRAI_EVIDENCE T18_FLASH_DATA=PASS");
        return 0;
    }
}
