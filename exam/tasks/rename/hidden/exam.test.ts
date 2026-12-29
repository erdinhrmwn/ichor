import { expect, test } from 'bun:test'
import * as all from './src'

test('the new name works', async () => {
  const user = await all.loadUser(1)
  expect(user && all.getUserName(user)).toBe('Ada Lovelace')
  expect(await all.route('/users/2')).toBe('Alan Turing')
  expect(await all.greetings.greet(2)).toBe('Hello Alan Turing')
  expect('getUser' in all).toBe(false)
})
