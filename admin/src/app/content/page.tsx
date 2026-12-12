import { Badge, Card, PageHeader, PrimaryButton } from "@/components/ui";

const blocks = [
  { title: "Bannière accueil — À la une", location: "Accueil · section À la une", status: "Publiée", tone: "green" as const },
  { title: "Page SEO Libreville", location: "Landing publique /libreville", status: "Publiée", tone: "green" as const },
  { title: "Article d’aide — Publier une annonce", location: "Centre d’aide", status: "Brouillon", tone: "gold" as const },
  { title: "Message d’accueil onboarding", location: "Onboarding slide 1", status: "Publiée", tone: "green" as const },
];

export default function ContentPage() {
  return (
    <>
      <PageHeader
        title="Gestion du contenu"
        subtitle="Bannières, pages éditoriales et contenus d’aide affichés dans l’app."
        action={<PrimaryButton>Nouveau contenu</PrimaryButton>}
      />
      <div className="grid gap-4 md:grid-cols-2">
        {blocks.map((b) => (
          <Card key={b.title} className="p-5">
            <div className="flex items-start justify-between gap-3">
              <div>
                <h2 className="font-semibold text-neutral-900">{b.title}</h2>
                <p className="mt-1 text-sm text-neutral-500">{b.location}</p>
              </div>
              <Badge tone={b.tone}>{b.status}</Badge>
            </div>
            <div className="mt-4 flex gap-2">
              <span className="rounded-full border border-neutral-300 px-3 py-1.5 text-xs font-semibold text-neutral-700">Modifier</span>
              <span className="rounded-full border border-neutral-300 px-3 py-1.5 text-xs font-semibold text-neutral-700">Prévisualiser</span>
            </div>
          </Card>
        ))}
      </div>
    </>
  );
}
