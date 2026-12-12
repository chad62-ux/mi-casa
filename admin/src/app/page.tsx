import Link from "next/link";
import { Badge, Card, PageHeader, StatCard } from "@/components/ui";

const bars = [42, 58, 51, 74, 66, 88, 79, 95, 84, 100, 92, 110];

const recent = [
  { title: "Villa contemporaine avec piscine", meta: "Sablière, Libreville · 1 450 000 FCFA/mois", status: "En modération", tone: "gold" as const },
  { title: "Appartement vue mer panoramique", meta: "Batterie IV, Libreville · 680 000 FCFA/mois", status: "Publiée", tone: "green" as const },
  { title: "Duplex familial sécurisé", meta: "Angondjé, Akanda · 520 000 FCFA/mois", status: "Publiée", tone: "green" as const },
  { title: "Plateau de bureau lumineux", meta: "Centre-ville, Libreville · 950 000 FCFA/mois", status: "Signalée", tone: "red" as const },
];

export default function DashboardPage() {
  return (
    <>
      <PageHeader
        title="Tableau de bord"
        subtitle="Vue d’ensemble de la marketplace — données de démonstration, branchement Supabase au Lot B."
      />
      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard label="Annonces actives" value="1 284" hint="+8 % ce mois-ci" />
        <StatCard label="En attente de modération" value="17" hint="Objectif : < 24 h" tone="gold" />
        <StatCard label="Agences vérifiées" value="46" hint="3 dossiers KYC en cours" />
        <StatCard label="Revenus (30 jours)" value="2,4 M FCFA" hint="Boosts + abonnements" tone="gold" />
      </div>

      <div className="mt-6 grid gap-6 lg:grid-cols-5">
        <Card className="p-5 lg:col-span-3">
          <h2 className="font-semibold text-neutral-900">Annonces publiées par semaine</h2>
          <div className="mt-4 flex h-40 items-end gap-2">
            {bars.map((h, i) => (
              <div key={i} className="flex flex-1 flex-col items-center gap-1">
                <div
                  className="w-full rounded-t-md bg-[#1F4E3D]"
                  style={{ height: `${(h / 110) * 100}%` }}
                />
                <span className="text-[10px] text-neutral-400">{i + 1}</span>
              </div>
            ))}
          </div>
          <p className="mt-3 text-xs text-neutral-500">12 dernières semaines · Libreville, Port-Gentil, Franceville, Owendo</p>
        </Card>
        <Card className="p-5 lg:col-span-2">
          <div className="flex items-center justify-between">
            <h2 className="font-semibold text-neutral-900">Dernières annonces</h2>
            <Link href="/moderation" className="text-sm font-semibold text-[#1F4E3D] hover:underline">
              File de modération
            </Link>
          </div>
          <ul className="mt-4 space-y-4">
            {recent.map((item) => (
              <li key={item.title} className="flex items-start justify-between gap-3">
                <div>
                  <p className="text-sm font-semibold text-neutral-900">{item.title}</p>
                  <p className="text-xs text-neutral-500">{item.meta}</p>
                </div>
                <Badge tone={item.tone}>{item.status}</Badge>
              </li>
            ))}
          </ul>
        </Card>
      </div>

      <Card className="mt-6 p-5">
        <h2 className="font-semibold text-neutral-900">Alertes</h2>
        <ul className="mt-3 space-y-2 text-sm text-neutral-700">
          <li>• 3 signalements critiques ouverts depuis plus de 24 h.</li>
          <li>• 1 renouvellement d’abonnement agence en souffrance (Pack Pro).</li>
          <li>• KYC Estuaire Immobilier SARL suspendu — dossier #KYC-2026-041 en attente de conformité.</li>
        </ul>
      </Card>
    </>
  );
}
