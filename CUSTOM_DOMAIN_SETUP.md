# Custom Domain Setup for Polyglot.fi

## For Production Deployment:

1. **Purchase Domain**: Register `polyglot.fi`

2. **Configure DNS**: Add CNAME record:
   ```
   polyglot.fi -> vb2j2-fp777-77774-qaafq-cai.ic0.app
   ```

3. **Update dfx.json**: Add custom domain configuration:
   ```json
   "poly_frontend_canister": {
     "type": "assets",
     "source": ["src/poly_frontend_canister/dist"],
     "custom_domains": ["polyglot.fi"],
     "dependencies": [...]
   }
   ```

## For Local Development:

Add to `/etc/hosts`:
```
127.0.0.1 polyglot.fi
```

Access via: `http://polyglot.fi:4943`
