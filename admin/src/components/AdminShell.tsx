"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import type { ReactNode } from "react";

const links = [
  { href: "/", label: "Tableau de bord" },
  { href: "/moderation", label: "File de modération" },
  { href: "/users", label: "Utilisateurs" },
  { href: "/agencies", label: "Agences" },
  { href: "/agencies/kyc", label: "Examen KYC" },
  { href: "/reports", label: "Signalements" },
  { href: "/cities", label: "Villes & Quartiers" },
  { href: "/payments", label: "Paiements & Abonnements" },
  { href: "/content", label: "Gestion du contenu" },
  { href: "/audit", label: "Journal d’audit" },
];

const bareRoutes = ["/login", "/mfa", "/forbidden"];

export function AdminShell({ children }: { children: ReactNode }) {
  const pathname = usePathname();
  if (bareRoutes.includes(pathname)) {
    return <>{children}</>;
  }

  return (
    <div className="flex min-h-screen bg-[#FCFDF9]">
      <aside className="sticky top-0 hidden h-screen w-64 shrink-0 flex-col bg-[#1F4E3D] text-white md:flex">
        <div className="flex items-center gap-3 px-5 py-5">
          <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#C9A227] text-lg font-bold text-[#1F4E3D]">
            M
          </div>
          <div>
            <p className="font-bold leading-tight">MI CASA</p>
            <p className="text-xs text-white/70">Back-office</p>
          </div>
        </div>
        <nav className="flex-1 space-y-1 overflow-y-auto px-3 pb-4">
          {links.map((link) => {
            const active =
              link.href === "/" ? pathname === "/" : pathname.startsWith(link.href);
            return (
              <Link
                key={link.href}
                href={link.href}
                className={`block rounded-lg px-3 py-2 text-sm font-medium transition ${
                  active
                    ? "bg-white/15 text-white"
                    : "text-white/75 hover:bg-white/10 hover:text-white"
                }`}
              >
                {link.label}
              </Link>
            );
          })}
        </nav>
        <div className="border-t border-white/15 px-5 py-4">
          <p className="text-sm font-semibold">Nadia Obiang</p>
          <p className="text-xs text-white/70">Administratrice · Libreville</p>
          <Link href="/login" className="mt-2 inline-block text-xs font-semibold text-[#C9A227] hover:underline">
            Se déconnecter
          </Link>
        </div>
      </aside>
      <div className="min-w-0 flex-1">
        <header className="sticky top-0 z-10 border-b border-neutral-200 bg-[#FCFDF9]/90 backdrop-blur">
          <div className="flex items-center gap-4 px-6 py-3">
            <div className="flex h-9 w-9 items-center justify-center rounded-lg bg-[#1F4E3D] font-bold text-white md:hidden">
              M
            </div>
            <input
              type="search"
              placeholder="Rechercher une annonce, un utilisateur, une agence…"
              className="w-full max-w-md rounded-full border border-neutral-300 bg-white px-4 py-2 text-sm outline-none focus:border-[#1F4E3D]"
            />
            <span className="ml-auto hidden items-center gap-2 rounded-full bg-emerald-100 px-3 py-1 text-xs font-semibold text-emerald-800 sm:inline-flex">
              <span className="h-2 w-2 rounded-full bg-emerald-600" />
              Services opérationnels
            </span>
          </div>
        </header>
        <main className="mx-auto w-full max-w-6xl px-6 py-6">{children}</main>
      </div>
    </div>
  );
}
