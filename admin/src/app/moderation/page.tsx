import Link from "next/link";
import { Badge, Cell, DataTable, GhostButton, PageHeader, PrimaryButton, Row } from "@/components/ui";

const rows = [
  { id: "villa-sabliere", title: "Villa contemporaine avec piscine", owner: "Estuaire Immo", city: "Libreville · Sablière", price: "1 450 000 FCFA/mois", reports: 0, age: "il y a 2 h", status: "En attente", tone: "gold" as const },
  { id: "duplex-angondje", title: "Duplex familial sécurisé", owner: "GabImmo Conseil", city: "Akanda · Angondjé", price: "520 000 FCFA/mois", reports: 2, age: "il y a 5 h", status: "Signalée", tone: "red" as const },
  { id: "appartement-batterie-iv", title: "Appartement vue mer panoramique", owner: "Estuaire Immo", city: "Libreville · Batterie IV", price: "680 000 FCFA/mois", reports: 0, age: "hier", status: "En attente", tone: "gold" as const },
  { id: "bureau-centre-ville", title: "Plateau de bureau lumineux", owner: "Marc Nzoghe", city: "Libreville · Centre-ville", price: "950 000 FCFA/mois", reports: 1, age: "il y a 2 j", status: "En attente", tone: "gold" as const },
];

export default function ModerationPage() {
  return (
    <>
      <PageHeader
        title="File de modération"
        subtitle="Annonces en attente de contrôle et signalements ouverts."
        action={<PrimaryButton>Actualiser la file</PrimaryButton>}
      />
      <div className="mb-4 flex flex-wrap gap-2">
        <Badge tone="green">Toutes (17)</Badge>
        <Badge tone="gold">En attente (12)</Badge>
        <Badge tone="red">Signalées (5)</Badge>
      </div>
      <DataTable head={["Annonce", "Propriétaire", "Ville · Quartier", "Prix", "Âge", "Statut", "Actions"]}>
        {rows.map((row) => (
          <Row key={row.id}>
            <Cell strong>
              <Link href={`/moderation/detail?id=${row.id}`} className="hover:text-[#1F4E3D] hover:underline">
                {row.title}
              </Link>
              {row.reports > 0 ? (
                <span className="block text-xs font-normal text-red-600">{row.reports} signalement(s)</span>
              ) : null}
            </Cell>
            <Cell>{row.owner}</Cell>
            <Cell>{row.city}</Cell>
            <Cell>{row.price}</Cell>
            <Cell>{row.age}</Cell>
            <Cell><Badge tone={row.tone}>{row.status}</Badge></Cell>
            <Cell>
              <div className="flex gap-2">
                <PrimaryButton>Approuver</PrimaryButton>
                <GhostButton>Rejeter</GhostButton>
              </div>
            </Cell>
          </Row>
        ))}
      </DataTable>
      <p className="mt-4 text-xs text-neutral-500">
        Démonstration : branchement Supabase (table <code>properties</code>, statut <code>pending_moderation</code>) au Lot B.
      </p>
    </>
  );
}
