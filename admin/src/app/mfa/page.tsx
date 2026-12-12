import Link from "next/link";

export default function MfaPage() {
  return (
    <main className="flex min-h-screen items-center justify-center bg-[#1F4E3D] px-4 py-10">
      <div className="w-full max-w-md rounded-3xl bg-white p-8 shadow-xl">
        <div className="flex h-14 w-14 items-center justify-center rounded-2xl bg-[#FBF3D5] text-2xl">
          🔐
        </div>
        <h1 className="mt-5 text-2xl font-bold text-neutral-900">Vérification en deux étapes</h1>
        <p className="mt-1 text-sm text-neutral-500">
          Saisissez le code à 6 chiffres généré par votre application d’authentification.
        </p>
        <form className="mt-6">
          <label htmlFor="code" className="text-sm font-semibold text-neutral-800">
            Code de vérification
          </label>
          <input
            id="code"
            inputMode="numeric"
            maxLength={6}
            placeholder="••••••"
            className="mt-1 w-full rounded-xl border border-neutral-300 px-4 py-3 text-center text-xl tracking-[0.5em] outline-none focus:border-[#1F4E3D]"
          />
          <Link
            href="/"
            className="mt-4 block rounded-full bg-[#1F4E3D] py-3 text-center text-sm font-semibold text-white transition hover:bg-[#173B2E]"
          >
            Vérifier et entrer
          </Link>
        </form>
        <p className="mt-4 text-center text-sm text-neutral-500">
          Code perdu ?{" "}
          <Link href="/login" className="font-semibold text-[#1F4E3D] hover:underline">
            Revenir à la connexion
          </Link>
        </p>
      </div>
    </main>
  );
}
