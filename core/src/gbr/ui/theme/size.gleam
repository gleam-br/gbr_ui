//// GBR: UITheme size helpers com protecao contra off-by-one e negativos.

import gbr/ui/theme

/// Retorna `SizeXxs`.
pub fn twice_small() -> theme.UISize {
  theme.SizeXxs
}

/// Retorna `SizeXs`.
pub fn extra_small() -> theme.UISize {
  theme.SizeXs
}

/// Retorna `SizeSm`.
pub fn small() -> theme.UISize {
  theme.SizeSm
}

/// Retorna `SizeMd`.
pub fn medium() -> theme.UISize {
  theme.SizeMd
}

/// Retorna `SizeLg`.
pub fn large() -> theme.UISize {
  theme.SizeLg
}

/// Retorna `SizeXl`.
pub fn extra_large() -> theme.UISize {
  theme.SizeXl
}

/// Retorna `SizeXxl`.
pub fn twice_large() -> theme.UISize {
  theme.SizeXxl
}

/// Decrementa um passo na escala de tamanho.
pub fn decrement(size: theme.UISize) -> theme.UISize {
  decrement_count(size, 1)
}

/// Incrementa um passo na escala de tamanho.
pub fn increment(size: theme.UISize) -> theme.UISize {
  increment_count(size, 1)
}

/// Decrementa `count` passos; valores `<= 0` retornam `size` sem loop.
pub fn decrement_count(size: theme.UISize, count: Int) -> theme.UISize {
  case count <= 0 {
    True -> size
    False -> decrement_count(step_down(size), count - 1)
  }
}

/// Incrementa `count` passos; valores `<= 0` retornam `size` sem loop.
pub fn increment_count(size: theme.UISize, count: Int) -> theme.UISize {
  case count <= 0 {
    True -> size
    False -> increment_count(step_up(size), count - 1)
  }
}

/// Desloca a escala de tamanho por `delta` passos (negativo ou positivo).
pub fn step(size: theme.UISize, delta: Int) -> theme.UISize {
  case delta < 0 {
    True -> decrement_count(size, -delta)
    False -> increment_count(size, delta)
  }
}

fn step_down(size: theme.UISize) -> theme.UISize {
  case size {
    theme.SizeXxl -> theme.SizeXl
    theme.SizeXl -> theme.SizeLg
    theme.SizeLg -> theme.SizeMd
    theme.SizeMd -> theme.SizeSm
    theme.SizeSm -> theme.SizeXs
    theme.SizeXs -> theme.SizeXxs
    theme.SizeXxs -> theme.SizeXxs
  }
}

fn step_up(size: theme.UISize) -> theme.UISize {
  case size {
    theme.SizeXxs -> theme.SizeXs
    theme.SizeXs -> theme.SizeSm
    theme.SizeSm -> theme.SizeMd
    theme.SizeMd -> theme.SizeLg
    theme.SizeLg -> theme.SizeXl
    theme.SizeXl -> theme.SizeXxl
    theme.SizeXxl -> theme.SizeXxl
  }
}
