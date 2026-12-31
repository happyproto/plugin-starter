import { describe, expect, it } from "internal.test";
import slugify from "example.slugify";

describe("example.slugify", () => {
  it("joins words with hyphens", async () => {
    expect(await slugify.slugify("  Hello, World!  ")).toBe("hello-world");
  });

  it("refuses a missing argument", async () => {
    await expect(slugify.slugify()).rejects.toThrow();
  });
});
