import { expect, mock, test } from 'bun:test'
import { loadUser, getUserName, greetings, route } from '../src'

test('loadUser finds a user', async () => {
  const user = await loadUser(1)
  expect(user && getUserName(user)).toBe('Ada Lovelace')
})

test('routes and greetings', async () => {
  expect(await route('/users/2')).toBe('Alan Turing')
  expect(await greetings.greet(9)).toBe('Hello')
})
