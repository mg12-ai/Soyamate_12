export type Priced = { mrp_paise: number; discount_percent: number; gst_percent: number };
export const priceWithGst = (p: Priced, withDiscount: boolean) =>
  Math.round(p.mrp_paise * (withDiscount ? 1 - p.discount_percent / 100 : 1) * (1 + p.gst_percent / 100));
export const rupees = (paise: number) => (paise / 100).toLocaleString("en-IN", { style: "currency", currency: "INR" });
