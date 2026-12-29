/** How many pages a list has. */
export function pageCount(items: number, size: number): number {
  return Math.ceil(items / size)
}

/** The items of one page. Pages are counted from 1. */
export function page<T>(list: T[], number: number, size: number): T[] {
  const start = (number - 1) * size
  return list.slice(start, start + size)
}
