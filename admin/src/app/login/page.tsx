import Link from "next/link";

export default function LoginPage() {
  return (
    <main className="flex min-h-screen items-center justify-center bg-[#1F4E3D] px-4 py-10">
      <div className="w-full max-w-md rounded-3xl bg-white p-8 shadow-xl">
        <div className="flex items-center gap-3">
          <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#C9A227] text-lg font-bold text-[#1F4E3D]">
            M
          </div>
          <div>
            <p className="font-bold text-neutral-900">MI CASA</p>
            <p className="text-xs text-neutral-500">Back-office administrateur</p>
          </div>
        </div>
        <h1 className="mt-6 text-2xl font-bold text-neutral-900">Connexion</h1>
        <p className="mt-1 text-sm text-neutral-500">
          Accès réservé à l’équipe MI CASA à Libreville.
        </p>
        <form className="mt-6 space-y-4">
          <div>
            <label htmlFor="email" className="text-sm font-semibold text-neutral-800">
              Adresse e-mail
            </label>
            <input
              id="email"
              type="email"
              placeholder="admin@micasa.ga"
              className="mt-1 w-full rounded-xl border border-neutral-300 px-4 py-3 text-sm outline-none focus:border-[#1F4E3D]"
            />
          </div>
          <div>
            <label htmlFor="password" className="text-sm font-semibold text-neutral-800">
              Mot de passe
            </label>
            <input
              id="password"
              type="password"
              placeholder="••••••••"
              className="mt-1 w-full rounded-xl border border-neutral-300 px-4 py-3 text-sm outline-none focus:border-[#1F4E3D]"
            />
          </div>
          <Link
            href="/mfa"
            className="block rounded-full bg-[#1F4E3D] py-3 text-center text-sm font-semibold text-white transition hover:bg-[#173B2E]"
          >
            Continuer vers la vérification
          </Link>
        </form>
        <p className="mt-4 text-center text-xs text-neutral-400">
          Démonstration : aucun compte réel n’est requis pour parcourir le back-office.
        </p>
      </div>
    </main>
  );
}
