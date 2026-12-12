import { Badge, Cell, DataTable, PageHeader, Row } from "@/components/ui";

const reports = [
  { target: "Duplex familial sécurisé", type: "Annonce", reason: "Photos trompeuses", reporter: "Utilisateur #4821", age: "il y a 3 h", status: "Ouvert", tone: "red" as const },
  { target: "Message de Marc Nzoghe", type: "Message", reason: "Contenu inapproprié", reporter: "Nadia Obiang", age: "hier", status: "Ouvert", tone: "red" as const },
  { target: "Plateau de bureau lumineux", type: "Annonce", reason: "Prix incohérent", reporter: "Utilisateur #1290", age: "il y a 2 j", status: "En examen", tone: "gold" as const },
  { target: "Appartement vue mer panoramique", type: "Annonce", reason: "Doublon suspecté", reporter: "Système", age: "il y a 4 j", status: "Résolu", tone: "green" as const },
];

export default function ReportsPage() {
  return (
    <>
      <PageHeader title="Signalements" subtitle="Contenu et échanges signalés par la communauté." />
      <div className="mb-4 flex flex-wrap gap-2">
        <Badge tone="red">Ouverts (2)</Badge>
        <Badge tone="gold">En examen (1)</Badge>
        <Badge tone="green">Résolus</Badge>
      </div>
      <DataTable head={["Cible", "Type", "Motif", "Signalé par", "Âge", "Statut"]}>
        {reports.map((r) => (
          <Row key={r.target + r.reason}>
            <Cell strong>{r.target}</Cell>
            <Cell>{r.type}</Cell>
            <Cell>{r.reason}</Cell>
            <Cell>{r.reporter}</Cell>
            <Cell>{r.age}</Cell>
            <Cell><Badge tone={r.tone}>{r.status}</Badge></Cell>
          </Row>
        ))}
      </DataTable>
    </>
  );
}
