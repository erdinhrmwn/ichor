import { expect, mock, test } from 'bun:test'
import { getUser, getUserName, greetings, route } from '../src'

test('getUser finds a user', async () => {
  const user = await getUser(1)
  expect(user && getUserName(user)).toBe('Ada Lovelace')
})

test('routes and greetings', async () => {
  expect(await route('/users/2')).toBe('Alan Turing')
  expect(await greetings.greet(9)).toBe('Hello')
})
