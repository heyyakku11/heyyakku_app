/// 0..1 progress of [t] between [a] and [b], clamped.
double ramp(double t, double a, double b) =>
    ((t - a) / (b - a)).clamp(0.0, 1.0);
