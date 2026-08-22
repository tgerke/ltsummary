# Common sources of error with tbl_survfit()

When [`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md)
and [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md)
are run after
[`tbl_survfit()`](https://tgerke.github.io/ltsummary/reference/tbl_survfit.md),
the formula and data of the original
[`survival::survfit()`](https://rdrr.io/pkg/survival/man/survfit.html)
call are evaluated again to count observations or compare the curves.
They are evaluated where
[`tbl_survfit()`](https://tgerke.github.io/ltsummary/reference/tbl_survfit.md)
was called, so the functions fail when the data frame is not available
there, for example when the model was fit inside a function or a loop.
Two ways to avoid the error:

1.  Let
    [`tbl_survfit()`](https://tgerke.github.io/ltsummary/reference/tbl_survfit.md)
    build the models by passing it the data frame. This works when the
    models are stratified. Instead of

        survfit(Surv(ttdeath, death) ~ trt, trial) |>
          tbl_survfit(times = c(12, 24))

    use

        trial |>
          tbl_survfit(y = Surv(ttdeath, death), include = trt, times = c(12, 24))

2.  Fit the model with the data frame inlined in the call, so that the
    `survfit` object carries its own data:

        fit <- do.call(survfit, list(Surv(ttdeath, death) ~ 1, data = trial))
        tbl_survfit(fit, times = c(12, 24))

## See also

Other survival tables:
[`add_n_survfit`](https://tgerke.github.io/ltsummary/reference/add_n_survfit.md),
[`add_nevent_survfit`](https://tgerke.github.io/ltsummary/reference/add_nevent_survfit.md),
[`add_p_survfit`](https://tgerke.github.io/ltsummary/reference/add_p_survfit.md),
[`tbl_survfit()`](https://tgerke.github.io/ltsummary/reference/tbl_survfit.md)
