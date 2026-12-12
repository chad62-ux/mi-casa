import Link from "next/link";

export default function ForbiddenPage() {
  return (
    <main className="flex min-h-screen flex-col items-center justify-center bg-[#FCFDF9] px-4 py-10 text-center">
      <p className="text-7xl font-bold tracking-tight text-[#C9A227]">403</p>
      <h1 className="mt-4 text-2xl font-bold text-neutral-900">Accès refusé</h1>
      <p className="mt-2 max-w-md text-sm leading-relaxed text-neutral-600">
        Votre rôle actuel ne permet pas d’accéder à cette section du back-office.
        Si vous pensez qu’il s’agit d’une erreur, contactez un administrateur MI CASA.
      </p>
      <Link
        href="/"
        className="mt-6 rounded-full bg-[#1F4E3D] px-6 py-3 text-sm font-semibold text-white transition hover:bg-[#173B2E]"
      >
        Retour au tableau de bord
      </Link>
    </main>
  );
}
