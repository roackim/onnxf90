module onnx_mod
  use iso_c_binding
  implicit none

  interface
    subroutine init_model(path) bind(C, name="init_model")
      import :: c_char
      character(kind=c_char) :: path(*)
    end subroutine

    subroutine run_model(input, output) bind(C, name="run_model")
      import :: c_float
      real(c_float) :: input(8)
      real(c_float) :: output(4)
    end subroutine
  end interface

end module onnx_mod