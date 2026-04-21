program test_onnx
  use iso_c_binding
  use onnx_mod
  implicit none

  real(c_float) :: input(8)
  real(c_float) :: output(4)

  input = [1.0_c_float, 2.0_c_float, 3.0_c_float, 4.0_c_float, &
           5.0_c_float, 6.0_c_float, 7.0_c_float, 8.0_c_float]

  call init_model("model/test_model.onnx"//c_null_char)
  call run_model(input, output)

  print '(A,8(I0,1X))', 'x = ', nint(input)
  print '(A,4(I0,1X))', 'y = ', nint(output)
end program test_onnx