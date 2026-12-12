import Link from "next/link";
import { Badge, Cell, DataTable, PageHeader, Row } from "@/components/ui";

const agencies = [
  { name: "Estuaire Immobilier SARL", city: "Libreville", listings: 8, plan: "Pack Pro", kyc: "Suspendue", tone: "red" as const, since: "2025" },
  { name: "GabImmo Conseil", city: "Libreville", listings: 21, plan: "Pack Pro", kyc: "Vérifiée", tone: "green" as const, since: "2024" },
  { name: "Ogooué Habitat", city: "Lambaréné", listings: 6, plan: "Essential", kyc: "En attente", tone: "gold" as const, since: "2026" },
  { name: "Port-Gentil Immo", city: "Port-Gentil", listings: 13, plan: "Essential", kyc: "Vérifiée", tone: "green" as const, since: "2025" },
];

export default function AgenciesPage() {
  return (
    <>
      <PageHeader title="Agences" subtitle="Espaces professionnels, formules et statut de vérification." />
      <DataTable head={["Agence", "Ville", "Annonces", "Formule", "Vérification KYC", "Depuis"]}>
        {agencies.map((a) => (
          <Row key={a.name}>
            <Cell strong>{a.name}</Cell>
            <Cell>{a.city}</Cell>
            <Cell>{a.listings}</Cell>
            <Cell>{a.plan}</Cell>
            <Cell><Badge tone={a.tone}>{a.kyc}</Badge></Cell>
            <Cell>{a.since}</Cell>
          </Row>
        ))}
      </DataTable>
      <p className="mt-4 text-sm">
        <Link href="/agencies/kyc" className="font-semibold text-[#1F4E3D] hover:underline">
          Ouvrir l’examen KYC en cours →
        </Link>
      </p>
    </>
  );
}
