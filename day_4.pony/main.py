COLORS = set("roygbv")


def shortest_repeating_unit(pattern: str, wildcard: str = "?"):
    if any(c != wildcard and c not in COLORS for c in pattern):
        return None

    n = len(pattern)

    for d in range(1, n + 1):
        for offset in range(d):
            unit = [None] * d
            valid = True

            for i, char in enumerate(pattern):
                j = (offset + i) % d

                if char != wildcard:
                    if unit[j] is not None and unit[j] != char:
                        valid = False
                        break
                    unit[j] = char

            if valid:
                unit = "".join(c if c is not None else "r" for c in unit)
                return unit

    return None


input = """
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
"""
result = 0
for line in input.splitlines():
    if line.strip():
        unit = shortest_repeating_unit(line.strip())
        result += len(unit)
print(result)
