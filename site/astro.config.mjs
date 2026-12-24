// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

// https://astro.build/config
export default defineConfig({
	site: 'https://getx-mvp.santosh-adhikari.com.np',
	integrations: [
		starlight({
			title: 'getx_mvp',
			description:
				'Get a Flutter MVP running in one command, then add features, flavors, Firebase and deployment when you need them.',
			social: [
				{ icon: 'github', label: 'GitHub', href: 'https://github.com/cntoss/getx_mvp' },
			],
			editLink: { baseUrl: 'https://github.com/cntoss/getx_mvp/edit/main/site/' },
			sidebar: [
				{
					label: 'Start here',
					items: [
						{ label: 'Getting started', slug: 'docs' },
						{ label: 'The generated app', slug: 'docs/generated-app' },
					],
				},
				{
					label: 'Commands',
					items: [
						{ label: 'create', slug: 'docs/commands/create' },
						{ label: 'make feature', slug: 'docs/commands/make-feature' },
						{ label: 'add flavors', slug: 'docs/commands/add-flavors' },
						{ label: 'add messaging, crashlytics, analytics', slug: 'docs/commands/add-firebase' },
						{ label: 'add deploy', slug: 'docs/commands/add-deploy' },
						{ label: 'add ai', slug: 'docs/commands/add-ai' },
					],
				},
				{
					label: 'Guides',
					items: [
						{ label: 'Connect your API', slug: 'docs/guides/connect-your-api' },
						{ label: 'Working with AI assistants', slug: 'docs/guides/ai-assistants' },
					],
				},
				{ label: 'Help and FAQ', slug: 'docs/help' },
			],
		}),
	],
});
