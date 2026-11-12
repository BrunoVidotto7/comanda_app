# Backend integration

**No integration has been implemented.** This document records how the app maps to the Models and what is still undefined.

## What MODELS.md is

`contracts/MODELS.md` documents the `lib-pos-integration` library, that is, the contract between the ordering platform and each POS integration. It is not the applications' API:

- The `/internal/v2/*` endpoints are internal, and the `config` field usually holds credentials.
- The website and the app **must not call** these endpoints.
- The data formats serve as a reference for types and mocks.

**Main open question:** who defines the API consumed by the applications. Status on 2026-11-08: still no answer.

## Planned mapping

| Need | Reference in the Models | Status |
|:--|:--|:--|
| Menu | `IMenuResponse` (section 5) | Covered |
| Current price and availability | `ILightMenuResponse` (section 6) | Covered; not in V1 |
| Totals preview | `ITotalsResponse` (9.4) | Covered |
| Order submission | `SubmitOrderRequest`, `ISubmitOrderResponse` | Partial |
| Check | `IPosCheck`, `ICheckItem` (9.1, 9.7) | Partial |
| Closing | `PayCheckRequest` (8.14) | Partial |
| Table validation | `ValidateTableRequest` (8.15) | Response undefined (9.13) |
| Restaurant data | `IStoreConfigurationResponse` (9.10) | Partial |

## Confirmed business decisions

| Topic | Decision |
|:--|:--|
| Table order type | `DINEIN`, with `dineInPriceOverride`, otherwise `price`, and `dineinFlag` |
| Check | A single list of items, as in `IPosCheck` |
| Closing | Can happen in the app and at the cashier, with no payment rules in V1 |
| Table state | Only "check open" |
| `included` field | Ignored in the price and not shown until confirmed |
| Restaurants | Multiple; the QR Code identifies the restaurant, not the table |
| Currency and language | BRL and pt-BR |
| Combos and sizes | Included in V1; swap sell left out |

## Information missing from the Models

The types used to fill these gaps are marked as provisional in the code.

| Gap | Impact |
|:--|:--|
| Restaurant identifier in requests | Web routes and app session |
| User, authentication, roles and waiter name (there is only `employeeId`) | Login, roles and identifying who serves |
| Table entity and table list | Table identification |
| Table number in `IPosCheck` and `SubmitOrderRequest` (only `displayText`, `notes` or `config`) | Link between check and table |
| How to add an order to a check that is already open | New orders on the same table |
| How to represent removing an ingredient in `OrderItem` | "Sem tomate" ("no tomato") reaching the kitchen |
| Closing without payment; list of payment methods (`tenderId`, only in free-form `pos-data`) | Real closing |
| Order preparation status | Tracking by the staff |
| Restaurant logo, photo and description | Presentation screen |
| Currency and time zone | Formatting and section hours |
| Tax column for `DINEIN` (there is `seatTax`, but no `dineInTax`) | Taxes; the front end does not compute them |
| Whether prices include tax | How the summary is displayed |

## Provisional interpretations on the web

Points where the Models are not explicit. To be confirmed with the backend.

| Point | Current interpretation |
|:--|:--|
| `availableHours` with `close` earlier than `open` | The window crosses midnight |
| Time zone | Provisional field `presentation.timeZone` in the profile; the Models do not give the restaurant's time zone |
| "Open now" status | Computed from `IStoreConfigurationResponse.hours`, ignoring rows with `opening: 0` or `seat: 0` |
| Domains of real images | To be defined, since `next/image` requires allowing the domains in `next.config.ts` |
| `SOFT`, `SUGARED` and `NGCI` values in `allergens` | Not shown, since their meaning is not defined |
| Restaurant profile | `store` follows `IStoreConfigurationResponse`; `presentation` (logo, cover, description) is provisional |
| "Starting at" price for products with sizes | Lowest price among the available sizes |

## Provisional abstractions in the app

| Abstraction | Reference in the Models | Still to define |
|:--|:--|:--|
| `AuthRepository`, `UserSession` | None | Authentication, session format, user, roles and link to the restaurant |
| `TableRepository.tableExists` | `ValidateTableRequest` (8.15), response undefined (9.13) | Validation response, accepted number range and how the app reaches this query |
| `CatalogRepository.getMenu`, `CatalogMenu` | `IMenuResponse` (section 5), read by `PosMenuDto` | How the app receives the menu and the restaurant identifier |
| `OrderRepository.submitOrder`, `SubmittedOrder` | `SubmitOrderRequest` (8.12), `ISubmitOrderResponse` (9.5) | Submission contract, table number in the order and adding to a check that is already open |
| `CheckRepository`, `TableCheck` | `IPosCheck` (9.7), `ICheckItem` (9.1), `GetCheckRequest` and `PayCheckRequest` (8.14) | How the app lists and reads checks, table number in the check and closing without payment |
| `UserRole`, `canPerform` | None | Roles and permission matrix |

Expected mapping for the real submission, not implemented yet: each `OrderLine` becomes an `OrderItem`, and each option becomes a row in `modifiers`, linked by `uniqueId` and `parentId`. The note maps to `specialNotes`.

Undefined points, beyond the gaps already listed:

- Removing an ingredient: the app records "sem Tomate" ("no Tomato") in the order, but the Models do not say how this reaches `OrderItem`.
- `minChoices`: the app treats it as a minimum quantity from the start (decision 025).
- Order total: the app adds up the items, without querying `ITotalsResponse`.

## Models rules to follow

- The menu is a graph: entities in a flat list, identified by `type` + `id` and connected by `links`.
- The order of `root` and of `links` defines the display order.
- Sauces are `MODI` groups, nested ones included, not a type of their own.
- Removable ingredients are `INGR` groups with `defaultQuantity: 1`.
- A size price is the full price; an option price is a surcharge.
- The product code is `plu`, optional and textual.
- `allergens` mixes allergens with diet, spiciness and beverage tags (section 5.11).
- Monetary values come in the currency's main unit, never in cents.
- Order display numbers: `customerCheckNumber`, otherwise `number`.
