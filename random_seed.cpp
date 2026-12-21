//Test SAST finding
#include <random>
#include <ctime>

std::mt19937 rng1(time(nullptr));       // Attacker can guess current time
std::default_random_engine rng2(42);    // Fixed seed is always reproducible
rng1.seed(clock());                     // CPU clock is also easily estimated
