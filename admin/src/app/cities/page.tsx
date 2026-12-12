import { Badge, Card, PageHeader, PrimaryButton } from "@/components/ui";

const cities: { name: string; listings: number; districts: string[] }[] = [
  { name: "Libreville", listings: 842, districts: ["Sablière", "Batterie IV", "Centre-ville", "Nzeng-Ayong", "Glass"] },
  { name: "Port-Gentil", listings: 214, districts: ["Centre", "Océan"] },
  { name: "Franceville", listings: 96, districts: ["Centre", "Mounana"] },
  { name: "Owendo", listings: 71, districts: ["Zone portuaire", "Alen"] },
  { name: "Akanda", listings: 58, districts: ["Angondjé", "Avorbam"] },
  { name: "Oyem", listings: 33, districts: ["Centre"] },
];

export default function CitiesPage() {
  return (
    <>
      <PageHeader
        title="Villes & Quartiers"
        subtitle="Référentiel géographique utilisé par les filtres de recherche."
        action={<PrimaryButton>Ajouter une ville</PrimaryButton>}
      />
      <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
        {cities.map((city) => (
          <Card key={city.name} className="p-5">
            <div className="flex items-center justify-between">
              <h2 className="font-semibold text-neutral-900">{city.name}</h2>
              <Badge tone="green">{city.listings} annonces</Badge>
            </div>
            <div className="mt-3 flex flex-wrap gap-2">
              {city.districts.map((d) => (
                <span key={d} className="rounded-full bg-neutral-100 px-2.5 py-1 text-xs font-medium text-neutral-700">
                  {d}
                </span>
              ))}
            </div>
          </Card>
        ))}
      </div>
      <Card className="mt-6 p-5">
        <h2 className="font-semibold text-neutral-900">Propositions en attente de validation</h2>
        <ul className="mt-3 space-y-2 text-sm text-neutral-700">
          <li>• « Nzeng-Ayong » proposée pour Libreville — en examen (délai 48 h)</li>
          <li>• « Île Mandji » proposée pour Port-Gentil — en examen</li>
        </ul>
      </Card>
    </>
  );
}
