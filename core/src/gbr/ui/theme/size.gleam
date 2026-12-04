//// GBR: UITheme size helpers

import gbr/ui/theme

pub fn twice_small() {
  theme.SizeXxs
}

pub fn extra_small() {
  theme.SizeXs
}

pub fn small() {
  theme.SizeSm
}

pub fn medium() {
  theme.SizeMd
}

pub fn large() {
  theme.SizeLg
}

pub fn extra_large() {
  theme.SizeXl
}

pub fn twice_large() {
  theme.SizeXxl
}

pub fn decrement(size: theme.UISize) {
  decrement_count(size, 0)
}

pub fn decrement_count(size: theme.UISize, count: Int) {
  let size = case size {
    theme.SizeXxl -> theme.SizeXl
    theme.SizeXl -> theme.SizeLg
    theme.SizeLg -> theme.SizeMd
    theme.SizeMd -> theme.SizeSm
    theme.SizeSm -> theme.SizeXs
    theme.SizeXs -> theme.SizeXxs
    theme.SizeXxs -> theme.SizeXxs
  }

  case count {
    0 -> size
    count -> decrement_count(size, count - 1)
  }
}
