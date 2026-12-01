class_name Constants
## Useful constants for everyday things.

## The maximum value of an 8-bit unsigned integer.
const UINT8_MAX: int = (1 << 8)  - 1 # 255
## The maximum value of a 16-bit unsigned integer.
const UINT16_MAX: int = (1 << 16) - 1 # 65535
## The maximum value of a 32-bit unsigned integer.
const UINT32_MAX: int = (1 << 32) - 1 # 4294967295

## The minimum value of an 8-bit signed integer.
const INT8_MIN: int = -(1 << 7)  # -128
## The minimum value of a 16-bit signed integer.
const INT16_MIN: int = -(1 << 15) # -32768
## The minimum value of a 32-bit signed integer.
const INT32_MIN: int = -(1 << 31) # -2147483648
## The minimum value of a 64-bit signed integer.
const INT64_MIN: int = -(1 << 63) # -9223372036854775808

## The maximum value of an 8-bit signed integer.
const INT8_MAX: int = (1 << 7)  - 1 # 127
## The maximum value of a 16-bit signed integer.
const INT16_MAX: int = (1 << 15) - 1 # 32767
## The maximum value of a 32-bit signed integer.
const INT32_MAX: int = (1 << 31) - 1 # 2147483647
## The maximum value of a 64-bit signed integer.
const INT64_MAX: int = (1 << 63) - 1 # 9223372036854775807
