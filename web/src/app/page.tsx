import Image from "next/image";

export default function Home() {
  return (
    <main className="flex min-h-dvh flex-col items-center justify-center">
      <Image src="/icon-512.png" alt="" width={192} height={192} preload />
      <h1 className="text-5xl font-bold tracking-tight">TapTap</h1>
    </main>
  );
}
