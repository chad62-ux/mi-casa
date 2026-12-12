import Link from "next/link";
import { Badge, Card, GhostButton, PageHeader, PrimaryButton } from "@/components/ui";

export default function ModerationDetailPage() {
  return (
    <>
      <Link href="/moderation" className="text-sm font-semibold text-[#1F4E3D] hover:underline">
        ← Retour à la file de modération
      </Link>
      <div className="mt-4">
        <PageHeader
          title="Détail modération"
          subtitle="Villa contemporaine avec piscine — Sablière, Libreville"
        />
      </div>
      <div className="grid gap-6 lg:grid-cols-5">
        <div className="space-y-4 lg:col-span-3">
          <Card className="overflow-hidden">
            <div className="grid grid-cols-3 gap-1">
              <div className="flex h-44 items-center justify-center bg-emerald-100 text-sm font-semibold text-emerald-900">Photo 1 · Façade</div>
              <div className="flex h-44 items-center justify-center bg-amber-100 text-sm font-semibold text-amber-900">Photo 2 · Piscine</div>
              <div className="flex h-44 items-center justify-center bg-sky-100 text-sm font-semibold text-sky-900">Photo 3 · Séjour</div>
            </div>
            <div className="p-5">
              <div className="flex flex-wrap items-center gap-2">
                <h2 className="text-lg font-bold text-neutral-900">Villa contemporaine avec piscine</h2>
                <Badge tone="gold">En modération</Badge>
                <Badge tone="green">Bien vérifié</Badge>
              </div>
              <p className="mt-2 text-sm leading-relaxed text-neutral-600">
                Villa lumineuse avec vaste séjour ouvrant sur terrasse et piscine, cuisine équipée,
                groupe électrogène, 4 chambres, 3 salles d’eau, 320 m². Gardiennage 24 h/24.
              </p>
              <dl className="mt-4 grid gap-3 text-sm sm:grid-cols-3">
                <div><dt className="text-neutral-500">Prix</dt><dd className="font-semibold">1 450 000 FCFA / mois</dd></div>
                <div><dt className="text-neutral-500">Surface</dt><dd className="font-semibold">320 m²</dd></div>
                <div><dt className="text-neutral-500">Meublé</dt><dd className="font-semibold">Oui</dd></div>
              </dl>
            </div>
          </Card>
          <Card className="p-5">
            <h3 className="font-semibold text-neutral-900">Motif de correction demandée</h3>
            <textarea
              className="mt-3 h-24 w-full rounded-xl border border-neutral-300 p-3 text-sm outline-none focus:border-[#1F4E3D]"
              placeholder="Ex. : la 2ᵉ photo correspond à un autre bien, merci de la remplacer."
              defaultValue=""
            />
            <div className="mt-3 flex flex-wrap gap-2">
              <PrimaryButton>Approuver l’annonce</PrimaryButton>
              <GhostButton>Demander une correction</GhostButton>
              <GhostButton>Rejeter</GhostButton>
            </div>
          </Card>
        </div>
        <div className="space-y-4 lg:col-span-2">
          <Card className="p-5">
            <h3 className="font-semibold text-neutral-900">Propriétaire</h3>
            <p className="mt-2 text-sm text-neutral-700">Estuaire Immo · Agence vérifiée</p>
            <p className="text-sm text-neutral-500">contact@estuaire-immo.ga</p>
            <p className="text-sm text-neutral-500">+241 011 74 28 90</p>
            <Link href="/agencies/kyc" className="mt-3 inline-block text-sm font-semibold text-[#1F4E3D] hover:underline">
              Voir le dossier KYC
            </Link>
          </Card>
          <Card className="p-5">
            <h3 className="font-semibold text-neutral-900">Contrôles</h3>
            <ul className="mt-3 space-y-2 text-sm text-neutral-700">
              <li>✓ Photos présentes (6)</li>
              <li>✓ Prix cohérent avec le quartier</li>
              <li>✓ Coordonnées complètes</li>
              <li>• Aucun signalement sur cette annonce</li>
            </ul>
          </Card>
          <Card className="p-5">
            <h3 className="font-semibold text-neutral-900">Risque juridique</h3>
            <p className="mt-2 text-sm text-neutral-600">
              Vérifiez que le mandat de gestion couvre cette mise en location avant approbation.
            </p>
          </Card>
        </div>
      </div>
    </>
  );
}
