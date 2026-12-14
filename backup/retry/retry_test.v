module retry

struct Counter {
mut:
	calls int
}

fn fail_times(mut c Counter, n int) fn () (int, string) {
	return fn [mut c, n] () (int, string) {
		c.calls++
		return if c.calls <= n { 1 } else { 0 }, 'out${c.calls}'
	}
}

fn test_success_first_try_runs_once() {
	mut c := Counter{}
	code, _ := run(fail_times(mut c, 0), 3, 0, fn (_ string) {})
	assert code == 0
	assert c.calls == 1
}

fn test_transient_failure_is_retried() {
	mut c := Counter{}
	code, _ := run(fail_times(mut c, 2), 3, 0, fn (_ string) {})
	assert code == 0
	assert c.calls == 3
}

fn test_persistent_failure_gives_up_with_last_output() {
	mut c := Counter{}
	code, out := run(fail_times(mut c, 99), 3, 0, fn (_ string) {})
	assert code == 1
	assert out == 'out3'
	assert c.calls == 3
}
