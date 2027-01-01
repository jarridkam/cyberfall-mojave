bool OnUseItem(Part::Pack pack, Object by)
{
    Content::Prototype gives = pack.gives;
    int64 count = pack.count;
    by.items.Remove(pack.object.record, 1);
    by.items.Add(gives, count);
    return true;
}
