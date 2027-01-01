# Offline highlighting

From the project root, run the following command and open the HTML file
in a browser. Keep mndoc-lite.js beside the HTML file.

    mndoc examples/lite.md examples/lite.html --javascript mndoc-lite.js

## Python

```python
# Select bright stars by apparent magnitude.
def visible(stars, limit=2.0):
    for name, mag in stars:
        if mag <= limit:
            yield f"★ {name}"

sky = [("Vega", 0.03), ("Polaris", 1.98)]
print(list(visible(sky)))
```

## R

```{r}
# A hash inside a string is not a comment.
visible <- function(stars, limit = 2.0) {
    keep <- stars$mag <= limit
    paste("#", stars$name[keep])
}

sky <- data.frame(name = c("Vega", "Polaris"),
                  mag = c(0.03, 1.98))
print(visible(sky))
```

## Plain text

```
# This line stays plain.
```
