#include <cmath>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <vector>

using integer = std::uint64_t;
struct Witness { integer index; integer start; };

int main(int argc, char** argv) {
    if (argc != 2) return 1;
    std::ifstream input(argv[1]);
    std::vector<Witness> rows;
    integer max_test = 0;
    for (Witness w; input >> w.index >> w.start;) {
        if (w.index != 113 + rows.size()) return 2;
        rows.push_back(w);
        const integer end_test = w.start + 4 * w.index;
        if (end_test > max_test) max_test = end_test;
    }
    if (rows.size() != 288) return 3;
    auto limit = static_cast<integer>(std::sqrt(static_cast<long double>(max_test)));
    while (limit + 1 <= max_test / (limit + 1)) ++limit;
    while (limit > max_test / limit) --limit;
    std::vector<bool> composite(limit + 1, false);
    std::vector<std::uint32_t> primes;
    for (integer p = 2; p <= limit; ++p) {
        if (composite[p]) continue;
        primes.push_back(static_cast<std::uint32_t>(p));
        if (p > limit / p) continue;
        for (integer n = p * p; n <= limit; n += p) composite[n] = true;
    }
    auto is_prime = [&](integer n) {
        if (n <= limit) return n >= 2 && !composite[n];
        for (integer p : primes) {
            if (p * p > n) break;
            if (n % p == 0) return false;
        }
        return true;
    };
    std::size_t alternatives = 0;
    for (const Witness& w : rows) {
        const integer gap = 2 * w.index;
        const integer p = w.start;
        const integer q = p + gap;
        if (!is_prime(p) || !is_prime(q)) return 4;
        for (integer n = p + 1; n < q; ++n) if (is_prime(n)) return 5;
        bool left = !is_prime(p - gap);
        bool right = !is_prime(q + gap);
        if (!left || !right) ++alternatives;
        for (integer n = p - gap + 1; !left && n < p; ++n) left = is_prime(n);
        for (integer n = q + 1; !right && n < q + gap; ++n) right = is_prime(n);
        if (!left || !right) return 6;
    }
    std::cout << "Verified every even isolated gap from 226 through 800 in "
              << rows.size() << " witnesses by trial division. "
              << alternatives << " cases use a nearer prime on at least one side.\n";
}
