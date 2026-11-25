# Alert platforms: recipes and quirks

Prefer the host tool's built-in browser (e.g., Antigravity's `browser` subagent
or another agent/IDE's embedded browser) for all browsing and live price checks.
Fall back to `chrome-devtools` MCP (attached to the owner's logged-in Chrome)
only when the host has no built-in browser or when a step strictly requires the
owner's logged-in Chrome session (such as managing alerts on Pelando, Promobit,
or Buscapé when not signed in on the built-in browser). When using
`chrome-devtools` MCP, open work in a new background tab and close it at the
end; never touch the owner's other tabs. Never use the Claude in Chrome
extension. Learned on 2026-11-17; updated 2026-11-24.

## Gmail senders

| Platform | Alert sender | Coupon / promo sources & ignore rules |
| --- | --- | --- |
| Promobit | `alertas@promobit.com.br` | Scan `news@insider.promobit.com.br` for store coupon roundups (Magalu, Amazon, ML, etc.) during status checks; ignore generic non-coupon promos |
| Pelando | `notificacoes@pelando.com.br` | — |
| Buscapé | `alerta-de-preco@pravc.buscape.com.br` | Ignore alert "criado/alterado" confirmations; scan `buscape@ofertas.buscape.com.br` only for store coupons/cashback campaigns |
| Direct stores | — | Search recent store emails `(cupom OR cupons OR "OFF" OR "código") newer_than:5d` for personal or seasonal codes (Magalu, Amazon, ML, KaBuM!, Fast Shop, LG, Samsung) |

## Pelando

- Manage: `https://www.pelando.com.br/meus-alertas?tab=gerenciar-alertas`.
  Matching posts: tab `?tab=promocoes-de-alertas` (shows expired ones too;
  read only those without "Expirada").
- Price history for a term: `https://www.pelando.com.br/busca/<term>` (posts
  with date, price, store; all expired ones still show the price).
- Matching is by **whole words**: `OLED55C6` does not match `OLED55C6PSA`.
  Create two terms per product: the full code and a short generic term
  (for example `C6K 55`).
- **Create:** focus the combobox `input[role=combobox]`, type the term, wait
  ~2.5 s for `#alert-autocomplete-listbox`, then click the option whose first
  line equals the typed term exactly and check its category ("em Todas as
  categorias" is safest; a category such as "Televisões" hides posts of the
  same term in other categories). **Never press Enter**: it picks the
  highlighted suggestion, which once created the term "oled" in "Consoles de
  videogame".
- **Price field quirk:** the "Até quanto você quer pagar?" input drops the
  second keystroke. Focus and select it, then press the digits one at a time
  with `End` between them (`2`, End, `3`, End, `5`, End, `0` → `2.350`).
  Read the value back before clicking "Continuar", then confirm the header
  "<term> · até R$ X" and click "Criar alerta".
- Pop-ups ("Ative suas notificações!", extension promo) block typing: click
  "Ok, entendi!" or the close button first.
- **Delete:** button `aria-label="Opções do alerta <term>"` → "Excluir
  alerta" → the confirmation names the term in quotes; check it, then confirm.
- The page shows notifications are off in Chrome; alerts still arrive by
  e-mail and app.

## Promobit

- Manage: home page → button `aria-label="Abrir lista de desejos"` → tab
  "Termos". The panel sometimes closes after saving; reopen it.
- **Create:** fill the textbox "Digite o termo desejado…", click "Adicionar".
  The new term appears first in the list with no price. Click its pen
  button → "Editar termo": set combobox "Categorias" (for example
  "Eletrônicos, Áudio e Vídeo" or "Eletrodomésticos"), click "Preço máximo"
  and type the value **in cents** (`235000` → `2.350,00`), check the
  value, then "Salvar alterações".
- A "Failed to interact" error from the tool often still registered the
  click; re-snapshot and count before retrying, to avoid duplicates (the site
  warns "Você já adicionou este termo").
- **Delete:** the `close` button with description "Remover termo" next to the
  term; no confirmation.
- Reload the page and reopen the list to confirm what was saved.

## Buscapé

- Alerts list: `https://www.buscape.com.br/alertas-de-preco` (redirects to
  `/conta/alertas-de-preco`). The list loads lazily: wait ~3 s and reload
  before counting.
- Alerts exist only for **catalog pages** (`/tv/<slug>`, `/home-theater/<slug>`,
  `/lavadora-roupas/<slug>` …). Search results link to `/lead` offers, which
  cannot hold alerts. Find the slug from category listings or by testing
  likely slugs with `fetch` (a non-catalog URL returns the title
  "… Com o melhor preço"). Some products have no catalog page or a page with
  "Produto indisponível no momento" and no alert box; record that in
  `Alertas Ativos`.
- **Create:** on the catalog page, the box
  `[class*=PriceAlertToggleBoxMinimal_PriceAlertToggleBoxMinimal]` has a
  `label` toggle "Criar alerta de preço" (the heart next to it is "salvar
  produto"; do not click it). The toggle creates an alert at a default price;
  close "Entendi", click `button[aria-label="Editar Alerta de Preço"]`, select
  the value textbox, type the value **in cents**, check it, click "Alterar".
  The box then reads "Alerta criado: R$ X".
- **Delete:** on the alerts list, find the "Excluir" link inside the card that
  contains the product name, click it, and confirm "Excluir" in the dialog
  "Deseja mesmo excluir esse alerta?" (it does not name the product). Reload
  the page before the next delete (the `#alert-delete` hash blocks the next
  dialog), then count the list again.
- Price history (12 months, excludes Amazon and coupons):
  `api-v1.zoom.com.br/restql/run-query/sherlock/product_price_history/1?tenant=DEFAULT&product_id=<id>&period=months&amount=12`.

## Live price checks

- Amazon search results: `div[data-component-type="s-search-result"]`, price
  in `.a-price .a-offscreen`, Pix when the card says "à vista no Pix".
- Mercado Livre: cards `li.ui-search-layout__item, div.poly-card`; condition
  filter for new items `_ITEM*CONDITION_2230284`, used `_ITEM*CONDITION_2230581`.
  Check the seller name on the card (official store, "Mercado Livre", known
  retailer) and the model code in the title.
- Store pages (LG, Samsung): price block plus "No PIX (x% de desconto)";
  "Avise-me quando chegar" means out of stock.

## Coupons and eligibility checks

Always verify whether a store coupon applies to the specific product listing
before discounting it from the price:

- **Magalu:** seasonal codes (e.g., `INFLU200BLACK`, `INFLU300BLACK`) require
  **"Vendido e entregue por Magalu"** (marketplace sellers are excluded), have
  minimum-order thresholds and activation caps, and may not stack with every
  promo. For appliances in the DF, also confirm the Magalu-sold SKU is **220V**
  before applying the coupon.
- **Amazon:** check the product page for an on-page coupon checkbox
  (`couponBadge` / `promoPriceBlockMessage`) first. Prime codes (e.g.,
  `PRIME70OFF`, `25BF26PRIME`) require Amazon Prime and usually apply only to a
  curated selection of items sold and delivered by Amazon, not every TV or
  appliance.
- **KaBuM!:** category coupons (e.g., TV codes like `LU5OFF`) apply only to
  items **sold and delivered by KaBuM!**. Listings fulfilled by marketplace
  sellers (such as Fast Shop inside KaBuM!) do not accept KaBuM! store coupons;
  check `sellerName` and `promotionBanner` / `campaignBanners`.
- **Mercado Livre:** percentage or fixed coupons (e.g., `OBRAPromobit`,
  electronics/home campaign codes) are usually limited to curated product lists,
  app-only, or MELI+ / Mercado Pago, and require a logged-in session to verify
  at checkout.
- **Fast Shop:** check app/first-purchase codes (e.g., `BEMVINDOAPP`) and
  Buscapé cashback, verifying whether they stack on the target SKU.
- **Reporting rule:** never mark `COMPRAR AGORA` on an untested coupon. When a
  coupon could not be validated live (login wall or bot block), show the base
  price and the conditional "if coupon applies" price side by side and mark it
  unverified.
