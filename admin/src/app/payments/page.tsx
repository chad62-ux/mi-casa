import { Badge, Cell, DataTable, PageHeader, Row, StatCard } from "@/components/ui";

const payments = [
  { ref: "MC-2026-8492", kind: "Boost 14 jours", who: "Estuaire Immo", operator: "Airtel Money", amount: "25 000 FCFA", status: "Confirmé", tone: "green" as const },
  { ref: "MC-2026-8419", kind: "Boost 7 jours", who: "Nadia Obiang", operator: "Airtel Money", amount: "15 000 FCFA", status: "En vérification", tone: "gold" as const },
  { ref: "MC-2026-8307", kind: "Abonnement Pro", who: "GabImmo Conseil", operator: "Moov Money", amount: "45 000 FCFA", status: "Confirmé", tone: "green" as const },
  { ref: "MC-2026-8288", kind: "Abonnement Pro", who: "Estuaire Immo", operator: "Airtel Money", amount: "45 000 FCFA", status: "Échoué", tone: "red" as const },
];

export default function PaymentsPage() {
  return (
    <>
      <PageHeader title="Paiements & Abonnements" subtitle="Transactions Mobile Money et formules agences (Airtel / Moov)." />
      <div className="mb-6 grid gap-4 sm:grid-cols-3">
        <StatCard label="Volume (30 jours)" value="2,4 M FCFA" hint="Toutes opérations confirmées" />
        <StatCard label="En vérification" value="4" hint="Délai opérateur dépassé" tone="gold" />
        <StatCard label="Échecs (7 jours)" value="11" hint="Solde insuffisant, annulés" tone="red" />
      </div>
      <DataTable head={["Référence", "Opération", "Client", "Opérateur", "Montant", "Statut"]}>
        {payments.map((p) => (
          <Row key={p.ref}>
            <Cell strong>{p.ref}</Cell>
            <Cell>{p.kind}</Cell>
            <Cell>{p.who}</Cell>
            <Cell>{p.operator}</Cell>
            <Cell>{p.amount}</Cell>
            <Cell><Badge tone={p.tone}>{p.status}</Badge></Cell>
          </Row>
        ))}
      </DataTable>
    </>
  );
}
