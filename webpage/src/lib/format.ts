/** 182500 -> "₦182,500" */
export function naira(amount: number): string {
  const sign = amount < 0 ? '-' : '';
  return `${sign}₦${Math.abs(amount).toLocaleString('en-NG')}`;
}
