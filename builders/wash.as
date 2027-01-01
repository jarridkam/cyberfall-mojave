void PlanWash(Part::Wash given, Curve path)
{
    path.width  = given.floor + given.slope * 2;
    path.margin = 1;
    path.dig    = given.deep + 0.1;
}

void BuildWash(Part::Wash given, Curve path)
{
    float   inner = given.floor * 0.5;
    float   outer = inner + given.slope;
    float   rim   = outer + given.rim;
    Profile body  = path.Profile(given.bank);
    body.Add(-rim, -1.5);
    body.Add(-rim, -0.12);
    body.finish = given.walk;
    body.Add(-outer - 0.4, -0.12);
    body.finish = given.edge;
    body.Add(-outer - 0.4, 0.2);
    body.Add(-outer, 0.2);
    body.finish = given.bank;
    body.Add(-inner, -given.deep);
    body.finish = given.bed;
    body.Add(-1.6, -given.deep - 0.08);
    body.finish = given.stream;
    body.Add(-1.1, -given.deep - 0.4);
    body.Add(1.1, -given.deep - 0.4);
    body.Add(1.6, -given.deep - 0.08);
    body.finish = given.bed;
    body.Add(inner, -given.deep);
    body.finish = given.bank;
    body.Add(outer, 0.2);
    body.finish = given.edge;
    body.Add(outer + 0.4, 0.2);
    body.Add(outer + 0.4, -0.12);
    body.finish = given.walk;
    body.Add(rim, -0.12);
    body.finish = given.bank;
    body.Add(rim, -1.5);
    body.Sweep(0, path.length);
}
