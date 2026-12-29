export type User = { id: number; first: string; last: string }

const all: User[] = [
  { id: 1, first: 'Ada', last: 'Lovelace' },
  { id: 2, first: 'Alan', last: 'Turing' },
]

/** Finds a user. See also getUserName. */
export async function loadUser(id: number): Promise<User | undefined> {
  return all.find((user) => user.id === id)
}

export function getUserName(user: User): string {
  return `${user.first} ${user.last}`
}
