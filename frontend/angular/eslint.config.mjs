// @ts-check
import eslint from "@eslint/js";
import tseslint from "typescript-eslint";
import angular from "angular-eslint";

// Layer rules (same idea as the backend and the Next client): app -> features -> shared.
// A lower layer never imports a higher one, and a feature never imports another feature.
const boundary = (message, patterns) => ({
  "no-restricted-imports": ["error", { patterns: patterns.map((group) => ({ group: [group], message })) }],
});

export default tseslint.config(
  { ignores: ["dist/**", ".angular/**", "node_modules/**", "coverage/**"] },
  {
    files: ["**/*.ts"],
    extends: [eslint.configs.recommended, ...tseslint.configs.recommended, ...angular.configs.tsRecommended],
    processor: angular.processInlineTemplates,
    rules: {
      "@angular-eslint/directive-selector": ["error", { type: "attribute", prefix: "app", style: "camelCase" }],
      "@angular-eslint/component-selector": ["error", { type: "element", prefix: "app", style: "kebab-case" }],
    },
  },
  {
    files: ["**/*.html"],
    extends: [...angular.configs.templateRecommended, ...angular.configs.templateAccessibility],
  },
  {
    files: ["src/app/shared/**/*.ts"],
    rules: boundary("shared must not import features or the app shell", ["**/features/**", "**/app.*"]),
  },
  {
    files: ["src/app/features/auth/**/*.ts"],
    rules: boundary("a feature must not import another feature or the app shell", ["**/features/profile/**", "**/app.*"]),
  },
  {
    files: ["src/app/features/profile/**/*.ts"],
    rules: boundary("a feature must not import another feature or the app shell", ["**/features/auth/**", "**/app.*"]),
  },
);
