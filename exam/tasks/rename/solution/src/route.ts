import api from '../api.json'
import * as users from './user'

/** Answers a request with what loadUser finds. */
export async function route(path: string): Promise<string> {
  const start = api.getUser.path.replace(':id', '')
  if (!path.startsWith(start)) return 'not found'
  const user = await users.loadUser(Number(path.slice(start.length)))
  return user ? users.getUserName(user) : 'no such user'
}
