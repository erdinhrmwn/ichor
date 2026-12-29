import { expect, test } from 'bun:test'
import { page } from '../src/pages'

test('the first page has the first items', () => {
  expect(page([1, 2, 3], 1, 2)).toEqual([1, 2])
})
