package cache

import "sync"

// Cache keeps what was loaded. It can be used from many goroutines.
type Cache struct {
	load    func(key string) (string, error)
	mu      sync.Mutex
	entries map[string]*entry
}

type entry struct {
	done  chan struct{}
	value string
	err   error
}

// New makes a cache that asks load for what it does not have yet.
func New(load func(key string) (string, error)) *Cache {
	return &Cache{load: load, entries: map[string]*entry{}}
}

// Get returns the value of a key.
func (c *Cache) Get(key string) (string, error) {
	c.mu.Lock()
	if e, ok := c.entries[key]; ok {
		c.mu.Unlock()
		<-e.done
		return e.value, e.err
	}
	e := &entry{done: make(chan struct{})}
	c.entries[key] = e
	c.mu.Unlock()

	e.value, e.err = c.load(key)
	if e.err != nil {
		c.mu.Lock()
		delete(c.entries, key)
		c.mu.Unlock()
	}
	close(e.done)
	return e.value, e.err
}
