#!/usr/bin/env python3
import sys, hashlib

def main():
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <string>")
        sys.exit(1)
    text = sys.argv[1]
    digest = hashlib.sha256(text.encode("utf-8")).hexdigest()
    print(digest)

if __name__ == "__main__":
    main()
