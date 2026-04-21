program test_onnx
  use iso_c_binding
  use onnx_mod
  implicit none

  real(c_float) :: input(8)
  real(c_float) :: output(4)

  input = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0]

  call load_model("model/test_model.onnx"//c_null_char)
  call run_model(input, output)

  print '(A,8(I0,1X))', 'x = ', nint(input)
  print '(A,4(I0,1X))', 'y = ', nint(output)
end program test_onnx