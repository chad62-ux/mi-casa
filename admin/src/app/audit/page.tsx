import { Cell, DataTable, PageHeader, Row } from "@/components/ui";

const entries = [
  { time: "11 déc. 2026 · 10:52", admin: "Nadia Obiang", action: "modération.approuver", target: "Annonce Appartement vue mer (Batterie IV)" },
  { time: "11 déc. 2026 · 09:14", admin: "Jean Oyono", action: "kyc.suspendre", target: "Estuaire Immobilier SARL · #KYC-2026-041" },
  { time: "10 déc. 2026 · 16:40", admin: "Système", action: "paiement.confirmer", target: "MC-2026-8492 · 25 000 FCFA" },
  { time: "10 déc. 2026 · 11:02", admin: "Nadia Obiang", action: "signalement.résoudre", target: "Message de Marc Nzoghe" },
  { time: "9 déc. 2026 · 15:21", admin: "Jean Oyono", action: "contenu.publier", target: "Page SEO Libreville" },
];

export default function AuditPage() {
  return (
    <>
      <PageHeader title="Journal d’audit" subtitle="Traçabilité des actions sensibles des administrateurs (immuable)." />
      <DataTable head={["Horodatage", "Administrateur", "Action", "Cible"]}>
        {entries.map((e) => (
          <Row key={e.time + e.action}>
            <Cell>{e.time}</Cell>
            <Cell strong>{e.admin}</Cell>
            <Cell>
              <code className="rounded bg-neutral-100 px-2 py-0.5 text-xs">{e.action}</code>
            </Cell>
            <Cell>{e.target}</Cell>
          </Row>
        ))}
      </DataTable>
    </>
  );
}
