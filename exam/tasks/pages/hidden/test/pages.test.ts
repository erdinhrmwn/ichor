import { expect, test } from 'bun:test'
import { page, pageCount } from '../src/pages'

test('pages', () => {
  expect(page([1, 2, 3], 1, 2)).toEqual([1, 2])
  expect(page([1, 2, 3], 2, 2)).toEqual([3])
  expect(page([1, 2, 3], 3, 2)).toEqual([])
  expect(page([], 1, 2)).toEqual([])
})

test('counts', () => {
  expect(pageCount(0, 10)).toBe(0)
  expect(pageCount(1, 10)).toBe(1)
  expect(pageCount(10, 10)).toBe(1)
  expect(pageCount(11, 10)).toBe(2)
})
