`example.slugify` turns text into a URL slug: lowercase, with each run of spaces and punctuation between words replaced by one hyphen.

```ts
import slugify from "example.slugify";

export default async function handle(input: { title: string }) {
  return { slug: await slugify.slugify(input.title) };
}
```

`slugify("  Hello, World!  ")` returns `"hello-world"`. Letters outside ASCII are kept, so `slugify("Crème brûlée")` returns `"crème-brûlée"`.

It declares no capabilities.
