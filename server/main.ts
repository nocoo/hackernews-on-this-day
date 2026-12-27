import packageInfo from "../package.json" with { type: "json" };

const [command, arg1, arg2] = process.argv.slice(2);

if (command === "--version") {
  console.log(packageInfo.version);
} else if (command === "--healthcheck") {
  const port = process.env.PORT ?? "7065";
  const target = arg1 || `http://127.0.0.1:${port}/api/live`;
  try {
    const response = await fetch(target, { signal: AbortSignal.timeout(5000) });
    if (!response.ok) process.exit(1);
    if (arg2) {
      const body = (await response.json()) as { revision?: string | null };
      if (body.revision !== arg2) process.exit(1);
    }
    process.exit(0);
  } catch {
    process.exit(1);
  }
} else {
  await import("./index.ts");
}
