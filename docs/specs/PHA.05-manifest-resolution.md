# Serving a Vite entry

`PhoenixAssets.entry!/1` resolves the paths that the production components
render. The [Vite manifest](https://vite.dev/guide/backend-integration)
identifies a chunk by its **key**. Two keys may refer to the same served
file and carry different dependencies. Keep both keys in the walk.

## Resolution rules

1. Visit the entry first. Follow static `imports` depth first in manifest
   order, once per key. A cycle terminates at the visited key. Skip missing
   imports and dynamic imports. An absent entry raises `KeyError`.
2. Keep absolute HTTP and HTTPS URLs. Give a local path a leading slash
   and apply the configured asset base once, trimming its trailing slashes.
   Compare the resulting strings exactly. No URL decoding or network
   resolution takes place.
3. Keep the first occurrence of each served stylesheet URL and each served
   chunk URL in their respective lists. Never preload the entry's own URL.
   An alias may still contribute styles or lead to another chunk.
4. Associate supplied integrity values with the served chunk URL. A missing
   value contributes nothing. Repeated values must agree. If two reachable
   chunks specify different values for one served URL, raise `ArgumentError`
   before rendering. An unreachable chunk cannot introduce a conflict.
5. The graph builder and disk budget use local manifest paths without
   applying the host's delivery base. The budget should traverse once.

## What to check

Exercise the public entry lookup and rendered head with local, root-relative
and absolute spellings of the same URL. Compare every static graph on three
keys with independent reachability by paths up to two edges. Include alias
and missing-key cases. Verify exact order separately on diamonds and cycles,
and exercise a generated Vite manifest. A finite graph check does not
establish behavior on arbitrary graphs or verify the contents of a file.
