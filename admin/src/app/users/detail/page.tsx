import Link from "next/link";
import { Badge, Card, GhostButton, PageHeader, PrimaryButton } from "@/components/ui";

export default function UserDetailPage() {
  return (
    <>
      <Link href="/users" className="text-sm font-semibold text-[#1F4E3D] hover:underline">
        ← Retour aux utilisateurs
      </Link>
      <div className="mt-4">
        <PageHeader
          title="Nadia Obiang"
          subtitle="Libreville · Particulier et agence"
          action={
            <div className="flex gap-2">
              <PrimaryButton>Marquer vérifié</PrimaryButton>
              <GhostButton>Suspendre le compte</GhostButton>
            </div>
          }
        />
      </div>
      <div className="grid gap-6 lg:grid-cols-3">
        <Card className="p-5 lg:col-span-2">
          <div className="flex items-center gap-3">
            <div className="flex h-14 w-14 items-center justify-center rounded-full bg-[#1F4E3D] text-lg font-bold text-white">NO</div>
            <div>
              <p className="font-semibold text-neutral-900">Nadia Obiang</p>
              <p className="text-sm text-neutral-500">nadia@micasa.ga · +241 077 45 12 89</p>
            </div>
            <Badge tone="green">Actif</Badge>
          </div>
          <dl className="mt-5 grid gap-4 text-sm sm:grid-cols-3">
            <div><dt className="text-neutral-500">Annonces</dt><dd className="font-semibold">8 actives</dd></div>
            <div><dt className="text-neutral-500">Note</dt><dd className="font-semibold">4,9 / 5</dd></div>
            <div><dt className="text-neutral-500">Inscription</dt><dd className="font-semibold">12 janv. 2026</dd></div>
          </dl>
          <h3 className="mt-6 font-semibold text-neutral-900">Annonces récentes</h3>
          <ul className="mt-2 space-y-2 text-sm text-neutral-700">
            <li>• Villa contemporaine avec piscine — Sablière · Publiée</li>
            <li>• Appartement vue mer panoramique — Batterie IV · Publiée</li>
            <li>• Duplex familial sécurisé — Angondjé · En modération</li>
          </ul>
        </Card>
        <div className="space-y-4">
          <Card className="p-5">
            <h3 className="font-semibold text-neutral-900">Identité</h3>
            <ul className="mt-2 space-y-1 text-sm text-neutral-700">
              <li>• Téléphone vérifié par OTP</li>
              <li>• E-mail confirmé</li>
              <li>• KYC agence : vérifié</li>
            </ul>
          </Card>
          <Card className="p-5">
            <h3 className="font-semibold text-neutral-900">Signalements reçus</h3>
            <p className="mt-2 text-sm text-neutral-600">Aucun signalement ouvert sur ce compte.</p>
          </Card>
        </div>
      </div>
    </>
  );
}
