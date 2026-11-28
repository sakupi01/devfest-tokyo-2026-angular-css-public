// @ts-check
const eslint = require('@eslint/js');
const { defineConfig } = require('eslint/config');
const tseslint = require('typescript-eslint');
const angular = require('angular-eslint');

module.exports = defineConfig([
  {
    files: ['**/*.ts'],
    extends: [
      eslint.configs.recommended,
      tseslint.configs.recommended,
      tseslint.configs.stylistic,
      angular.configs.tsRecommended,
    ],
    processor: angular.processInlineTemplates,
    rules: {
      complexity: ['error', { max: 5 }],
      'no-restricted-syntax': [
        'error',
        {
          selector:
            "Decorator[expression.callee.name='Component'] Property[key.name='templateUrl']",
          message: 'テンプレートはインラインで書く。',
        },
        {
          selector: "Decorator[expression.callee.name='Component'] Property[key.name='styles']",
          message: 'スタイルは styleUrl の CSS ファイルに書く。',
        },
      ],
      '@angular-eslint/directive-selector': [
        'error',
        {
          type: 'attribute',
          prefix: 'app',
          style: 'camelCase',
        },
      ],
      '@angular-eslint/component-selector': [
        'error',
        {
          type: 'element',
          prefix: 'app',
          style: 'kebab-case',
        },
      ],
    },
  },
  {
    files: ['src/**/*.ts'],
    rules: {
      'no-restricted-globals': ['error', { name: 'Date', message: '時刻は Temporal で扱う。' }],
    },
  },
  {
    files: ['src/app/*/**/*.ts'],
    ignores: ['src/app/shared/**'],
    rules: {
      'no-restricted-imports': [
        'error',
        {
          patterns: [
            {
              regex: '^\\.\\./(?!app\\.state$|shared/)',
              message: 'feature は app.state.ts と shared/ にだけ依存する。',
            },
          ],
        },
      ],
    },
  },
  {
    files: ['src/app/shared/**/*.ts'],
    ignores: ['src/app/shared/domain/**'],
    rules: {
      'no-restricted-imports': [
        'error',
        {
          patterns: [
            {
              regex: '^\\.\\./\\.\\./',
              message: 'shared/ は app.state.ts と feature に依存しない。',
            },
          ],
        },
      ],
    },
  },
  {
    files: ['src/app/shared/domain/**/*.ts'],
    rules: {
      'no-restricted-imports': [
        'error',
        {
          patterns: [
            {
              regex: '^\\.\\./\\.\\./',
              message: 'shared/ は app.state.ts と feature に依存しない。',
            },
            { regex: '^@angular/', message: 'shared/domain/ は Angular に依存しない。' },
          ],
        },
      ],
    },
  },
  {
    files: ['**/*.html'],
    extends: [angular.configs.templateRecommended, angular.configs.templateAccessibility],
    rules: {
      '@angular-eslint/template/cyclomatic-complexity': ['error', { maxComplexity: 5 }],
    },
  },
]);
