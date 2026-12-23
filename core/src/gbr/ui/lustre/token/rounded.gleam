//// Tokens 'rounded-*-*'

import gbr/ui/lustre
import gbr/ui/theme

pub fn size_to_rounded_all(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "rounded-3xl"
    theme.SizeXl -> "rounded-2xl"
    theme.SizeLg -> "rounded-xl"
    theme.SizeMd -> "rounded-lg"
    theme.SizeSm -> "rounded-md"
    theme.SizeXs -> "rounded-sm"
    theme.SizeXxs -> "rounded-xs"
  }
  |> lustre.Class
}

pub fn size_to_rounded_top(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "rounded-t-3xl"
    theme.SizeXl -> "rounded-t-2xl"
    theme.SizeLg -> "rounded-t-xl"
    theme.SizeMd -> "rounded-t-lg"
    theme.SizeSm -> "rounded-t-md"
    theme.SizeXs -> "rounded-t-sm"
    theme.SizeXxs -> "rounded-t-xs"
  }
  |> lustre.Class
}

pub fn size_to_rounded_bottom(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "rounded-b-3xl"
    theme.SizeXl -> "rounded-b-2xl"
    theme.SizeLg -> "rounded-b-xl"
    theme.SizeMd -> "rounded-b-lg"
    theme.SizeSm -> "rounded-b-md"
    theme.SizeXs -> "rounded-b-sm"
    theme.SizeXxs -> "rounded-b-xs"
  }
  |> lustre.Class
}

pub fn size_to_rounded_left(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "rounded-l-3xl"
    theme.SizeXl -> "rounded-l-2xl"
    theme.SizeLg -> "rounded-l-xl"
    theme.SizeMd -> "rounded-l-lg"
    theme.SizeSm -> "rounded-l-md"
    theme.SizeXs -> "rounded-l-sm"
    theme.SizeXxs -> "rounded-l-xs"
  }
  |> lustre.Class
}

pub fn size_to_rounded_right(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "rounded-r-3xl"
    theme.SizeXl -> "rounded-r-2xl"
    theme.SizeLg -> "rounded-r-xl"
    theme.SizeMd -> "rounded-r-lg"
    theme.SizeSm -> "rounded-r-md"
    theme.SizeXs -> "rounded-r-sm"
    theme.SizeXxs -> "rounded-r-xs"
  }
  |> lustre.Class
}

pub fn size_to_rounded_top_left(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "rounded-tl-3xl"
    theme.SizeXl -> "rounded-tl-2xl"
    theme.SizeLg -> "rounded-tl-xl"
    theme.SizeMd -> "rounded-tl-lg"
    theme.SizeSm -> "rounded-tl-md"
    theme.SizeXs -> "rounded-tl-sm"
    theme.SizeXxs -> "rounded-tl-xs"
  }
  |> lustre.Class
}

pub fn size_to_rounded_top_right(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "rounded-tr-3xl"
    theme.SizeXl -> "rounded-tr-2xl"
    theme.SizeLg -> "rounded-tr-xl"
    theme.SizeMd -> "rounded-tr-lg"
    theme.SizeSm -> "rounded-tr-md"
    theme.SizeXs -> "rounded-tr-sm"
    theme.SizeXxs -> "rounded-tr-xs"
  }
  |> lustre.Class
}

pub fn size_to_rounded_bottom_left(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "rounded-bl-3xl"
    theme.SizeXl -> "rounded-bl-2xl"
    theme.SizeLg -> "rounded-bl-xl"
    theme.SizeMd -> "rounded-bl-lg"
    theme.SizeSm -> "rounded-bl-md"
    theme.SizeXs -> "rounded-bl-sm"
    theme.SizeXxs -> "rounded-bl-xs"
  }
  |> lustre.Class
}

pub fn size_to_rounded_bottom_right(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "rounded-br-3xl"
    theme.SizeXl -> "rounded-br-2xl"
    theme.SizeLg -> "rounded-br-xl"
    theme.SizeMd -> "rounded-br-lg"
    theme.SizeSm -> "rounded-br-md"
    theme.SizeXs -> "rounded-br-sm"
    theme.SizeXxs -> "rounded-br-xs"
  }
  |> lustre.Class
}

pub fn size_to_rounded_start(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "rounded-s-3xl"
    theme.SizeXl -> "rounded-s-2xl"
    theme.SizeLg -> "rounded-s-xl"
    theme.SizeMd -> "rounded-s-lg"
    theme.SizeSm -> "rounded-s-md"
    theme.SizeXs -> "rounded-s-sm"
    theme.SizeXxs -> "rounded-s-xs"
  }
  |> lustre.Class
}

pub fn size_to_rounded_end(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "rounded-e-3xl"
    theme.SizeXl -> "rounded-e-2xl"
    theme.SizeLg -> "rounded-e-xl"
    theme.SizeMd -> "rounded-e-lg"
    theme.SizeSm -> "rounded-e-md"
    theme.SizeXs -> "rounded-e-sm"
    theme.SizeXxs -> "rounded-e-xs"
  }
  |> lustre.Class
}

pub fn size_to_rounded_start_start(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "rounded-ss-3xl"
    theme.SizeXl -> "rounded-ss-2xl"
    theme.SizeLg -> "rounded-ss-xl"
    theme.SizeMd -> "rounded-ss-lg"
    theme.SizeSm -> "rounded-ss-md"
    theme.SizeXs -> "rounded-ss-sm"
    theme.SizeXxs -> "rounded-ss-xs"
  }
  |> lustre.Class
}

pub fn size_to_rounded_start_end(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "rounded-se-3xl"
    theme.SizeXl -> "rounded-se-2xl"
    theme.SizeLg -> "rounded-se-xl"
    theme.SizeMd -> "rounded-se-lg"
    theme.SizeSm -> "rounded-se-md"
    theme.SizeXs -> "rounded-se-sm"
    theme.SizeXxs -> "rounded-se-xs"
  }
  |> lustre.Class
}

pub fn size_to_rounded_end_start(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "rounded-es-3xl"
    theme.SizeXl -> "rounded-es-2xl"
    theme.SizeLg -> "rounded-es-xl"
    theme.SizeMd -> "rounded-es-lg"
    theme.SizeSm -> "rounded-es-md"
    theme.SizeXs -> "rounded-es-sm"
    theme.SizeXxs -> "rounded-es-xs"
  }
  |> lustre.Class
}

pub fn size_to_rounded_end_end(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "rounded-ee-3xl"
    theme.SizeXl -> "rounded-ee-2xl"
    theme.SizeLg -> "rounded-ee-xl"
    theme.SizeMd -> "rounded-ee-lg"
    theme.SizeSm -> "rounded-ee-md"
    theme.SizeXs -> "rounded-ee-sm"
    theme.SizeXxs -> "rounded-ee-xs"
  }
  |> lustre.Class
}
