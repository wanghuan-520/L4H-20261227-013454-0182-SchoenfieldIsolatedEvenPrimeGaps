#include <algorithm>
#include <cstdint>
#include <iostream>
#include <map>
#include <vector>
using N = uint64_t;
using U = __uint128_t;

N powmod(N a, N e, N n) {
    N r = 1;
    for (; e; e /= 2) {
        if (e & 1) r = (U(r) * a) % n;
        a = (U(a) * a) % n;
    }
    return r;
}

struct Gap {N n, p, left, right;};
int main() {
    std::vector<Gap> gaps;
    N maxp = 0;
    Gap g;
    while (std::cin >> g.n >> g.p >> g.left >> g.right) {
        maxp = std::max(maxp, g.p+4*g.n);
        gaps.push_back(g);
    }
    N limit=1;
    while (limit*limit < maxp) limit *= 2;
    std::vector<bool> composite(limit+1);
    std::vector<N> primes;
    for (N i=2; i<=limit; ++i) {
        if (composite[i]) continue;
        primes.push_back(i);
        if (i*i<=limit)
            for (N j=i*i;j<=limit;j+=i) composite[j]=true;
    }
    auto factor = [&](N x) {
        std::vector<N> fs;
        for (N p:primes) {
            if (p*p>x) break;
            while (x%p==0) {
                fs.push_back(p);
                x/=p;
            }
        }
        if (x>1) fs.push_back(x);
        return fs;
    };
    std::map<N,std::vector<N>> certs;
    auto register_prime = [&](auto &&step,N p) -> void {
        if (p<=1000 || certs.count(p)) return;
        auto fs=factor(p-1);
        for (N q:fs) step(step,q);
        certs.emplace(p,fs);
    };
    for(auto [n,p,l,r]:gaps) {
        auto q=p+2*n;
        register_prime(register_prime,p);
        register_prime(register_prime,q);
        if(l) register_prime(register_prime,l);
        if(r) register_prime(register_prime,r);
        std::cout<<"G "<<n<<" "<<p<<" "<<l<<" "<<r;
        for (N h:{p-2*n,p+4*n}) {
            auto f=factor(h);
            std::cout<<" "<<(f.size()>1?f.front():0);
        }
        for (N h=p+1;h<q;++h) {
            auto f=factor(h);
            if(f.size()<2) return 1;
            std::cout<<" "<<f.front();
        }
        std::cout<<"\n";
    }
    for (const auto &[p,fs]:certs) {
        N a=2;
        for (;a<p;++a) {
            if (powmod(a,p-1,p)!=1) continue;
            if (std::all_of(fs.begin(),fs.end(),[&](N q){return powmod(a,(p-1)/q,p)!=1;})) break;
        }
        if (a==p) return 2;
        std::cout<<"P "<<p<<" "<<a;
        for(N q:fs) std::cout<<" "<<q;
        std::cout<<"\n";
    }
}
