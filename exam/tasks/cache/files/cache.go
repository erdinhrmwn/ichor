package cache

// Cache keeps what was loaded.
type Cache struct {
	load   func(key string) (string, error)
	values map[string]string
}

// New makes a cache that asks load for what it does not have yet.
func New(load func(key string) (string, error)) *Cache {
	return &Cache{load: load, values: map[string]string{}}
}

// Get returns the value of a key.
func (c *Cache) Get(key string) (string, error) {
	if value, ok := c.values[key]; ok {
		return value, nil
	}
	value, err := c.load(key)
	if err != nil {
		return "", err
	}
	c.values[key] = value
	return value, nil
}
