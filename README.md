# Salesforce LWC Digital Experiences

> **Walkthrough (placeholder):** A short GIF or video walkthrough will be embedded here when recorded.

A Salesforce DX collection of 32 Lightning Web Components for CRM record pages and Experience Cloud sites. The components range from reusable content and media displays to interactive experiences and examples of Salesforce data integrations.

## Problem statement and business use case

Salesforce teams often need small, focused experiences on record pages and customer-facing sites without building and deploying a separate application. This project provides configurable LWCs that admins and developers can add to Salesforce pages, including CRM-aware components that use Salesforce data services and interactive components that manage their own UI state.

The collection is also a practical starting point for evaluating LWC patterns: page configuration with `@api`, reactive data with `@wire`, imperative Apex calls, record updates, and event-driven refreshes.

## Architecture

```mermaid
flowchart TD
    Admin[Salesforce admin or developer] --> Page[Lightning record page or Experience Cloud page]
    Page --> LWC[Configurable LWC<br/>@api properties and record context]
    LWC --> UI[Component UI and local state]
    LWC -->|@wire| LDS[Lightning Data Service / UI API]
    LWC -->|@wire| GraphQL[UI GraphQL API]
    LWC -->|imperative calls| Apex[Apex controllers and services]
    LWC -->|subscribe / unsubscribe| Events[Platform Events or Change Data Capture]
    LDS --> UI
    GraphQL --> UI
    Apex --> UI
    Events -->|refresh or update UI| LWC
```

- **Component communication:** Components are primarily self-contained and configured through public `@api` properties and Salesforce page context. There is no Lightning Message Service or shared pub-sub implementation in the current LWC source. `touchCounter` dispatches a window-level `changebubbletext` custom event; this is not a general component messaging layer.
- **Reactive data:** Components such as `caseProgressIndicator`, `digitalPromiseCertificate`, and `getRecordGraphQL` use `@wire` with UI API or the GraphQL API. UI API record data is managed by Lightning Data Service; the project does not define an additional shared client cache.
- **Imperative server calls:** `agentforceHomepage`, `geeta`, `siteVisitor`, and `weatherShow` call Apex imperatively or through wired Apex. Referenced Apex classes and their org-side configuration must be available when deploying the corresponding components.
- **Event-driven updates:** `caseProgressIndicator`, `liveDateTimeMessage`, and `recordUpdateAlert` use `lightning/empApi` subscriptions. These require the corresponding event channel and permissions in the target org.
- **Other dependencies:** Some components reference custom objects/fields, custom labels, static resources, or Apex classes. Deploying the complete `force-app` package is safer than deploying only the LWC folder.

## Component catalog

All components are under [`force-app/main/default/lwc`](./force-app/main/default/lwc).

| Component                   | Purpose                                                                      |
| --------------------------- | ---------------------------------------------------------------------------- |
| `agentforceHomepage`        | Agentforce landing-page content backed by Apex banner URLs and custom labels |
| `arrowOfLoveGame`           | Interactive arrow-themed experience                                          |
| `caseProgressIndicator`     | Case status display/update using UI API and an event subscription            |
| `chocolateFortune`          | Interactive fortune reveal                                                   |
| `chocolateGiftSelector`     | Chocolate gift selection experience                                          |
| `demo`                      | Lightning modal example                                                      |
| `digitalPromiseCertificate` | Creates and displays a promise certificate                                   |
| `dreamTeddy`                | Teddy-themed interactive experience                                          |
| `geeta`                     | Displays a verse using an Apex integration                                   |
| `geetainfo`                 | Geeta information display                                                    |
| `getRecordGraphQL`          | Record data example using the UI GraphQL API                                 |
| `imageCustom`               | Configurable image and text display                                          |
| `lightningModal`            | Configurable modal experience                                                |
| `liveDateTimeMessage`       | Live message display using a platform event subscription                     |
| `loveBubbles`               | Animated message bubbles                                                     |
| `magicScrollProposal`       | Scroll-themed message experience                                             |
| `musicPlayer`               | Configurable music player                                                    |
| `photoAlbum`                | Configurable photo album                                                     |
| `recordUpdateAlert`         | Record-change alert using an event subscription                              |
| `rotatePhotos`              | Rotating photo display                                                       |
| `runawayButton`             | Configurable interactive button                                              |
| `siteTitle`                 | Configurable site title and image                                            |
| `siteVisitor`               | Visitor count backed by Apex                                                 |
| `teddyBuilder`              | Teddy customization experience                                               |
| `textDisplayCustom`         | Configurable text display                                                    |
| `textOnImage`               | Configurable text overlay on an image                                        |
| `themetoggle`               | Theme toggle example                                                         |
| `touchCounter`              | Touch counter with a 108-bead mala display                                   |
| `valentineCardGenerator`    | Valentine card generator                                                     |
| `valentineForm`             | Configurable form with Salesforce toast feedback                             |
| `weatherShow`               | Weather display backed by Apex                                               |
| `xml2json`                  | XML-to-JSON conversion utility                                               |

## Requirements

- Salesforce CLI (`sf`) and access to a Salesforce org
- Node.js 20 or later and npm

## Local development

Install dependencies and run the checks:

```bash
npm ci
npm run lint
npm test
npm run prettier:verify
```

Jest tests live beside their components in `__tests__` directories. They run with the Salesforce LWC Jest test environment and do not require an authenticated Salesforce org.

## Deploy

Authorize a development or sandbox org, then deploy the project package:

```bash
sf org login web --alias dev --instance-url https://login.salesforce.com
sf project deploy start --source-dir force-app --target-org dev
```

For a sandbox, use `https://test.salesforce.com` as the instance URL. Review the deploy preview first if needed:

```bash
sf project deploy preview --source-dir force-app --target-org dev
```

The deployment can require additional org setup for referenced Apex classes, custom objects and fields, platform events, labels, static resources, and permissions.

## Continuous integration

GitHub Actions runs ESLint on the Jest suites and runs the Jest suite for pushes and pull requests to `main`. The workflow uses `npm ci` to install the versions recorded in `package-lock.json`.

The existing project-wide `npm run lint` command also covers legacy Aura and LWC source files. It currently reports pre-existing lint errors in those files; CI scopes its lint gate to the Jest tests added for this repository rather than masking or broadly rewriting existing components.
