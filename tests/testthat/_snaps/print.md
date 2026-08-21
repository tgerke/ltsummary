# print() renders through lt and returns the object invisibly

    Code
      print(x, print_engine = "data.frame")
    Output
       **Characteristic** **N = 200**
                      Age 60 (53, 68)
                  Unknown          11
                    Grade        <NA>
                        I    62 (31%)
                       II    83 (42%)
                      III    55 (28%)

---

    Code
      print(x)
    Output
       **Characteristic** **N = 200**
                      Age 60 (53, 68)
                  Unknown          11
                    Grade        <NA>
                        I    62 (31%)
                       II    83 (42%)
                      III    55 (28%)

---

    Code
      print(x, print_engine = "gt")
    Condition
      Error:
      ! The `print_engine` argument must be one of "lt", "data.frame".

