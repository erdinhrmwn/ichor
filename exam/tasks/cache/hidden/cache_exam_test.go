package cache

import (
	"errors"
	"fmt"
	"sync"
	"sync/atomic"
	"testing"
	"time"
)

func TestOnce(t *testing.T) {
	var calls atomic.Int32
	c := New(func(key string) (string, error) {
		calls.Add(1)
		time.Sleep(50 * time.Millisecond)
		return "v" + key, nil
	})
	var all sync.WaitGroup
	for i := 0; i < 50; i++ {
		all.Add(1)
		go func() {
			defer all.Done()
			if v, err := c.Get("a"); v != "va" || err != nil {
				t.Errorf("got %q, %v", v, err)
			}
		}()
	}
	all.Wait()
	c.Get("a")
	if calls.Load() != 1 {
		t.Errorf("loaded %d times", calls.Load())
	}
}

func TestSideBySide(t *testing.T) {
	c := New(func(key string) (string, error) {
		time.Sleep(200 * time.Millisecond)
		return key, nil
	})
	start := time.Now()
	var all sync.WaitGroup
	for i := 0; i < 10; i++ {
		all.Add(1)
		go func(key string) {
			defer all.Done()
			c.Get(key)
		}(fmt.Sprint(i))
	}
	all.Wait()
	if time.Since(start) > time.Second {
		t.Errorf("keys waited for each other: %v", time.Since(start))
	}
}

func TestFailure(t *testing.T) {
	var calls atomic.Int32
	c := New(func(key string) (string, error) {
		if calls.Add(1) == 1 {
			return "", errors.New("not now")
		}
		return "ok", nil
	})
	if _, err := c.Get("a"); err == nil {
		t.Error("the failure is lost")
	}
	if v, err := c.Get("a"); v != "ok" || err != nil {
		t.Errorf("the failure was kept: %q, %v", v, err)
	}
}
