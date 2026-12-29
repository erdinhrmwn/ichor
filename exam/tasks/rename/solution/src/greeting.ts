import { loadUser as find, getUserName } from './user'

export async function greet(id: number): Promise<string> {
  const user = await find(id)
  return user ? `Hello ${getUserName(user)}` : 'Hello'
}
