//// Tokens 'border-*-*'

import gbr/ui/lustre
import gbr/ui/theme

pub fn size_to_border_all(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "border-7"
    theme.SizeXl -> "border-6"
    theme.SizeLg -> "border-5"
    theme.SizeMd -> "border-4"
    theme.SizeSm -> "border-3"
    theme.SizeXs -> "border-2"
    theme.SizeXxs -> "border-1"
  }
  |> lustre.Class
}

pub fn size_to_border_top(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "border-t-7"
    theme.SizeXl -> "border-t-6"
    theme.SizeLg -> "border-t-5"
    theme.SizeMd -> "border-t-4"
    theme.SizeSm -> "border-t-3"
    theme.SizeXs -> "border-t-2"
    theme.SizeXxs -> "border-t-1"
  }
  |> lustre.Class
}

pub fn size_to_border_bottom(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "border-b-7"
    theme.SizeXl -> "border-b-6"
    theme.SizeLg -> "border-b-5"
    theme.SizeMd -> "border-b-4"
    theme.SizeSm -> "border-b-3"
    theme.SizeXs -> "border-b-2"
    theme.SizeXxs -> "border-b-1"
  }
  |> lustre.Class
}

pub fn size_to_border_left(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "border-l-7"
    theme.SizeXl -> "border-l-6"
    theme.SizeLg -> "border-l-5"
    theme.SizeMd -> "border-l-4"
    theme.SizeSm -> "border-l-3"
    theme.SizeXs -> "border-l-2"
    theme.SizeXxs -> "border-l-1"
  }
  |> lustre.Class
}

pub fn size_to_border_right(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "border-r-7"
    theme.SizeXl -> "border-r-6"
    theme.SizeLg -> "border-r-5"
    theme.SizeMd -> "border-r-4"
    theme.SizeSm -> "border-r-3"
    theme.SizeXs -> "border-r-2"
    theme.SizeXxs -> "border-r-1"
  }
  |> lustre.Class
}

pub fn size_to_border_top_left(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "border-tl-7"
    theme.SizeXl -> "border-tl-6"
    theme.SizeLg -> "border-tl-5"
    theme.SizeMd -> "border-tl-4"
    theme.SizeSm -> "border-tl-3"
    theme.SizeXs -> "border-tl-2"
    theme.SizeXxs -> "border-tl-1"
  }
  |> lustre.Class
}

pub fn size_to_border_top_right(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "border-tr-7"
    theme.SizeXl -> "border-tr-6"
    theme.SizeLg -> "border-tr-5"
    theme.SizeMd -> "border-tr-4"
    theme.SizeSm -> "border-tr-3"
    theme.SizeXs -> "border-tr-2"
    theme.SizeXxs -> "border-tr-1"
  }
  |> lustre.Class
}

pub fn size_to_border_bottom_left(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "border-bl-7"
    theme.SizeXl -> "border-bl-6"
    theme.SizeLg -> "border-bl-5"
    theme.SizeMd -> "border-bl-4"
    theme.SizeSm -> "border-bl-3"
    theme.SizeXs -> "border-bl-2"
    theme.SizeXxs -> "border-bl-1"
  }
  |> lustre.Class
}

pub fn size_to_border_bottom_right(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "border-br-7"
    theme.SizeXl -> "border-br-6"
    theme.SizeLg -> "border-br-5"
    theme.SizeMd -> "border-br-4"
    theme.SizeSm -> "border-br-3"
    theme.SizeXs -> "border-br-2"
    theme.SizeXxs -> "border-br-1"
  }
  |> lustre.Class
}

pub fn size_to_border_start(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "border-s-7"
    theme.SizeXl -> "border-s-6"
    theme.SizeLg -> "border-s-5"
    theme.SizeMd -> "border-s-4"
    theme.SizeSm -> "border-s-3"
    theme.SizeXs -> "border-s-2"
    theme.SizeXxs -> "border-s-1"
  }
  |> lustre.Class
}

pub fn size_to_border_end(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "border-e-7"
    theme.SizeXl -> "border-e-6"
    theme.SizeLg -> "border-e-5"
    theme.SizeMd -> "border-e-4"
    theme.SizeSm -> "border-e-3"
    theme.SizeXs -> "border-e-2"
    theme.SizeXxs -> "border-e-1"
  }
  |> lustre.Class
}

pub fn size_to_border_start_start(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "border-ss-7"
    theme.SizeXl -> "border-ss-6"
    theme.SizeLg -> "border-ss-5"
    theme.SizeMd -> "border-ss-4"
    theme.SizeSm -> "border-ss-3"
    theme.SizeXs -> "border-ss-2"
    theme.SizeXxs -> "border-ss-1"
  }
  |> lustre.Class
}

pub fn size_to_border_start_end(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "border-se-7"
    theme.SizeXl -> "border-se-6"
    theme.SizeLg -> "border-se-5"
    theme.SizeMd -> "border-se-4"
    theme.SizeSm -> "border-se-3"
    theme.SizeXs -> "border-se-2"
    theme.SizeXxs -> "border-se-1"
  }
  |> lustre.Class
}

pub fn size_to_border_end_start(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "border-es-7"
    theme.SizeXl -> "border-es-6"
    theme.SizeLg -> "border-es-5"
    theme.SizeMd -> "border-es-4"
    theme.SizeSm -> "border-es-3"
    theme.SizeXs -> "border-es-2"
    theme.SizeXxs -> "border-es-1"
  }
  |> lustre.Class
}

pub fn size_to_border_end_end(size: theme.UISize) {
  case size {
    theme.SizeXxl -> "border-ee-7"
    theme.SizeXl -> "border-ee-6"
    theme.SizeLg -> "border-ee-5"
    theme.SizeMd -> "border-ee-4"
    theme.SizeSm -> "border-ee-3"
    theme.SizeXs -> "border-ee-2"
    theme.SizeXxs -> "border-ee-1"
  }
  |> lustre.Class
}
