import type { Viewport } from "next";
import Image from "next/image";
import styles from "./page.module.css";

export const viewport: Viewport = { viewportFit: "cover" };

const providers = [
  { name: "Apple", logo: "/auth/apple-logo.svg", width: 31, height: 44 },
  { name: "Google", logo: "/auth/google-logo.png", width: 20, height: 20 },
];

export default function LoginPage() {
  return (
    <main className={styles.screen}>
      <div className={styles.brand}>
        <Image
          className={styles.logo}
          src="/icon-512.png"
          alt=""
          width={192}
          height={192}
          preload
        />
        <h1 className="text-5xl font-bold tracking-tight">TapTap</h1>
      </div>

      <div className="flex w-full max-w-sm flex-col gap-3">
        {providers.map(({ name, logo, width, height }) => (
          <button
            key={name}
            type="button"
            disabled
            className="grid min-h-14 grid-cols-[2.5rem_1fr_2.5rem] items-center justify-items-center rounded-full bg-white px-4 text-[17px] font-semibold text-black"
          >
            <Image src={logo} alt="" width={width} height={height} unoptimized />
            <span>{name}로 계속하기</span>
          </button>
        ))}
      </div>
    </main>
  );
}
