import Link from "next/link";
import { Badge, Card, GhostButton, PageHeader, PrimaryButton } from "@/components/ui";

const docs = [
  { name: "Registre de commerce (RCCM)", file: "rccm_estuaire_2026.pdf · 1,4 Mo", status: "Rejeté", tone: "red" as const },
  { name: "Attestation NIF", file: "nif_estuaire_2026.pdf · 620 Ko", status: "Valide", tone: "green" as const },
  { name: "Pièce d’identité du gérant", file: "cni_nadia_obiang.jpg · 840 Ko", status: "Valide", tone: "green" as const },
  { name: "Mandat signé", file: "mandat_estuaire_2026.pdf · 620 Ko", status: "En examen", tone: "gold" as const },
];

export default function KycPage() {
  return (
    <>
      <Link href="/agencies" className="text-sm font-semibold text-[#1F4E3D] hover:underline">
        ← Retour aux agences
      </Link>
      <div className="mt-4">
        <PageHeader
          title="Examen KYC agence"
          subtitle="Estuaire Immobilier SARL · Réf. #KYC-2026-041 · déposé le 10 mars 2026"
          action={<Badge tone="red">Vérification suspendue</Badge>}
        />
      </div>
      <div className="grid gap-6 lg:grid-cols-5">
        <Card className="p-5 lg:col-span-3">
          <h2 className="font-semibold text-neutral-900">Pièces justificatives</h2>
          <ul className="mt-4 space-y-3">
            {docs.map((d) => (
              <li key={d.name} className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-neutral-200 px-4 py-3">
                <div>
                  <p className="text-sm font-semibold text-neutral-900">{d.name}</p>
                  <p className="text-xs text-neutral-500">{d.file}</p>
                </div>
                <Badge tone={d.tone}>{d.status}</Badge>
              </li>
            ))}
          </ul>
          <div className="mt-5 rounded-xl bg-red-50 p-4 text-sm text-red-900">
            <p className="font-semibold">Motif de suspension</p>
            <p className="mt-1">
              Incohérence relevée entre le numéro RCCM déclaré et le document transmis. Le statut
              vérifié est suspendu jusqu’à validation du justificatif original.
            </p>
          </div>
          <div className="mt-4 flex flex-wrap gap-2">
            <PrimaryButton>Valider le dossier</PrimaryButton>
            <GhostButton>Redemander une pièce</GhostButton>
            <GhostButton>Refuser</GhostButton>
          </div>
        </Card>
        <div className="space-y-4 lg:col-span-2">
          <Card className="p-5">
            <h3 className="font-semibold text-neutral-900">Impact actuel</h3>
            <ul className="mt-2 space-y-2 text-sm text-neutral-700">
              <li>• 8 annonces masquées des résultats</li>
              <li>• Mise en ligne de nouvelles annonces désactivée</li>
              <li>• Brouillons et messages clients conservés</li>
            </ul>
          </Card>
          <Card className="p-5">
            <h3 className="font-semibold text-neutral-900">Historique</h3>
            <ul className="mt-2 space-y-2 text-sm text-neutral-600">
              <li>10 mars 2026 — Dossier déposé</li>
              <li>11 mars 2026 — RCCM rejeté : document flou, cachet illisible</li>
              <li>12 mars 2026 — Suspension par l’équipe conformité</li>
            </ul>
          </Card>
        </div>
      </div>
    </>
  );
}
