import Link from "next/link";
import { Badge, Cell, DataTable, PageHeader, Row } from "@/components/ui";

const users = [
  { name: "Nadia Obiang", city: "Libreville", role: "Agence", listings: 8, joined: "12 janv. 2026", status: "Actif", tone: "green" as const },
  { name: "Marc Nzoghe", city: "Port-Gentil", role: "Particulier", listings: 2, joined: "3 févr. 2026", status: "Actif", tone: "green" as const },
  { name: "Clarisse Mba", city: "Franceville", role: "Particulier", listings: 1, joined: "18 févr. 2026", status: "Actif", tone: "green" as const },
  { name: "Jean Oyono", city: "Owendo", role: "Particulier", listings: 0, joined: "2 mars 2026", status: "Suspendu", tone: "red" as const },
];

export default function UsersPage() {
  return (
    <>
      <PageHeader title="Utilisateurs" subtitle="Comptes particuliers et professionnels de la marketplace." />
      <DataTable head={["Utilisateur", "Ville", "Rôle", "Annonces", "Inscription", "Statut"]}>
        {users.map((u) => (
          <Row key={u.name}>
            <Cell strong>
              <Link href="/users/detail" className="hover:text-[#1F4E3D] hover:underline">{u.name}</Link>
            </Cell>
            <Cell>{u.city}</Cell>
            <Cell>{u.role}</Cell>
            <Cell>{u.listings}</Cell>
            <Cell>{u.joined}</Cell>
            <Cell><Badge tone={u.tone}>{u.status}</Badge></Cell>
          </Row>
        ))}
      </DataTable>
    </>
  );
}
