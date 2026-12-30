"""The native starter_core puts the complete deck first in both the deck and
pool. Retain the guaranteed signatures, but let the remaining cards be edited."""
def apply(run, info):
    if info.get("when") != "run_start":
        return
    from content import CHARACTERS
    from mods.five_ds_character_pack.deckdata import DECKS
    import campaign
    index = run.get("character")
    if type(index) is not int or not 0 <= index < len(CHARACTERS):
        return
    char = CHARACTERS[index]
    spec = DECKS.get(char.get("mod_key"))
    if not spec:
        return
    names = spec["cards"] + spec["starter_core"]
    if any(name not in campaign.BY_NAME for name in names):
        return
    expected = [campaign.BY_NAME[n]["id"] for n in names]
    if run.get("guaranteed") != expected or run.get("pool", [])[:len(expected)] != expected:
        return  # preserve any foreign mode that deliberately replaces the starting deck
    run["guaranteed"] = expected[:len(spec["cards"])]
