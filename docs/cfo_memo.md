# Memo to CFO — Brewcraft FY26 revenue (Arun Yogesh M)
**Answer first: FY26 Net Revenue was ₹2,16,25,179 (₹216.3L), not Marketing's ₹1,40,30,048. Finance is right — it is much higher.**
Confidence: high on direction and within ~1% on the total. Remaining uncertainty: 10 invalid-dated orders excluded,
30 imputed line prices, 2 catalogue-missing SKUs; none can move the total by more than ~₹1L combined.

## 1. Targets FY26
| Region | Net Revenue | Target (revised) | Attainment |
|---|---|---|---|
| India | ₹1,20,09,312 | ₹1,12,25,000 | **107.0%** |
| UK | ₹58,46,339 | ₹64,75,000 | 90.3% |
| US | ₹37,69,528 | ₹47,00,000 | 80.2% |
| Total | ₹2,16,25,179 | ₹2,24,00,000 | 96.5% |

## 2. Growth vs FY25
Total ₹1,93,98,367 → ₹2,16,25,179 (**+11.5%**). India +33.7% (₹89.8L→₹120.1L) drives all growth;
UK flat (-0.5%), US -16.9% (₹45.4L→₹37.7L, orders 1,127→837). By channel: marketplace +54.7%
(₹37.8L→₹58.4L, orders 989→1,568) while web +1.0% — growth is India + marketplace, masking US web decline.

## 3. Returns
Overall refunds ₹11.3L in FY26 (return rate ~5.0% of net sales). Equipment returns most: Burr Grinder Pro
11.5% of its sales (₹3.11L refunds), French Press 8.9%, Pour-over Kettle 8.8%. A specific defect —
"Defective - burr misalignment", 14 returns, ₹1,85,756 — appears only Oct–Dec 2025, all Burr Grinder Pro:
a batch quality issue worth a supplier claim, not general returns noise.

## 4. Why Marketing's ₹1,40,30,048 differs (gap ₹75.9L)
1. **Marketplace excluded entirely** — ₹58.4L of FY26 net revenue never enters their web-only query.
2. **Delivered-only + exact-case status** — misses Shipped/Returned valid orders and ~25% of delivered
   orders stored as delivered/DELIVERED/'Delivered '.
3. **No FX/definition discipline** — order_total at face value (GBP/USD unconverted, shipping in, discount
   sometimes ignored), UTC not IST, refunds filtered by reason and fanned out by line/return joins.
Their number is a web-delivered subset, not company Net Revenue. Recommend Finance definitions (this model) as the single source.
