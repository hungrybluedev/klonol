module retry

import time

// run calls attempt up to `attempts` times, pausing `pause_secs` between tries,
// and returns the first success or the last failure.
pub fn run(attempt fn () (int, string), attempts int, pause_secs int, log fn (string)) (int, string) {
	mut code := 0
	mut out := ''
	for i in 1 .. attempts + 1 {
		code, out = attempt()
		if code == 0 {
			return code, out
		}
		if i < attempts {
			log('attempt ${i}/${attempts} failed, retrying in ${pause_secs}s')
			time.sleep(pause_secs * time.second)
		}
	}
	return code, out
}
