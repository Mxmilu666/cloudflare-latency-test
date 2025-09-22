# cloudflare-latency-test
A lightweight Bash script to measure latency and detect the Cloudflare colo (data center) hit for different Cloudflare plans.

## Features
- **Lightweight**: Minimal Bash script, no extra libraries required  
- **Endpoints**: Test latency to a list of endpoints  
- **Colo Info**: Report the Cloudflare colo and city for each successful test  
- **Average Latency**: Print the average latency across successful nodes

## Requirements
- Bash
- `curl` available in your PATH

## One-line run command

```bash
bash <(curl -s https://raw.githubusercontent.com/Mxmilu666/cloudflare-latency-test/main/test.sh)
```

### Result
```bash
cloudflare-latency-test
GitHub: https://github.com/Mxmilu666/cloudflare-latency-test
-----------------------------------------
[*] Downloading server list...
[*] Downloading colo data...
[*] Testing latency...
PLANS        URL                            LATENCY(ms)  COLO
Free         nyalo.li                       211.67       SEA(Seattle, WA, United States)
Pro          cdnjs.com                      191.73       SEA(Seattle, WA, United States)
Pro          nodejs.org                     99.96        HKG(Hong Kong)
Pro          jsdelivr.com                   404.02       SJC(San Jose, CA, United States)
Business     nafstore.net                   164.16       SEA(Seattle, WA, United States)
Business     waverhost.com                  252.15       NRT(Tokyo, Japan)
Business     thetrevorproject.org           231.01       LAX(Los Angeles, CA, United States)
Business     voteamerica.com                113.40       HKG(Hong Kong)
Enterprise   www.cloudflare.com             92.52        HKG(Hong Kong)
Enterprise   polestar.com                   98.40        HKG(Hong Kong)
Enterprise   www.ncr.com                    105.91       HKG(Hong Kong)
Enterprise   discordapp.com                 TIMEOUT      ERROR
Enterprise   awa.fan                        189.00       LHR(London, United Kingdom)
```

## Thanks
Thanks to https://cftest.kangjw.me/ for inspiration and useful test endpoints.

## License
`MIT LICENSE`