"""5D's pack integration, scoped strictly to its own characters and relics."""
import sys
from .deckdata import DECKS, GATES, FUSIONS

ERA_ID = "rd-complete-collection"
ERAS = ("gx", "5ds", "zexal", "arcv", "vrains")
_DISABLED = set()

def _active_mask():
    """Use the collection's effective era profile, then native saved options."""
    import mod_hooks
    import mod_events
    entry = next((m for m in mod_hooks.enabled() if m.get("id") == ERA_ID), None)
    if entry is None:
        return 0
    pkg = entry.get("package")
    active = getattr(sys.modules.get("mods." + pkg + ".installed_eras"), "ACTIVE", None) if isinstance(pkg, str) else None
    if isinstance(active, (list, tuple)) and all(isinstance(x, str) for x in active):
        return sum(1 << i for i, era in enumerate(ERAS) if era in active)
    options = mod_events.options().get(ERA_ID, {})
    if not isinstance(options, dict):
        options = {}
    return sum(1 << i for i, era in enumerate(ERAS) if options.get(era) is not False)

def _hide(content, index, char):
    """Keep IDs stable; only hide unavailable pack characters and their routes."""
    key = char["mod_key"]
    _DISABLED.add(key)
    if index in content.PLAYABLE_IDS:
        content.PLAYABLE_IDS.remove(index)
    content.GAME_DECKS.pop(index, None)
    content.FIXED_OPPONENTS.pop(str(index), None)
    # Avoid the native missing-card verification on a deliberately hidden character.
    char["cards"] = []
    char["starter_core"] = []
    char["starting_relic"] = "none"
    char["playable"] = False
    # Hidden era decks should not leave unobtainable recruitment achievements.
    import mod_hooks
    import mod_unlocks
    mod_unlocks.LOCKS.pop(("duelist", str(index)), None)
    rows = mod_hooks._rule_files()["achievements"]
    rows[:] = [r for r in rows if not (r.get("mod") == "5D's Character Pack" and r.get("id") == "recruit-" + key)]
    pack = content.PACK_BY_ID.get(DECKS[key]["pack"])
    if pack:
        pack["draft_only"] = True
        pack["shop_chance"] = 0
        pack["characters"] = []
        content.PACKS[:] = [p for p in content.PACKS if p.get("id") != pack["id"]]

def _install_recruitment(content):
    """Re-evaluate the native requirements and migrate the free testing roster.

    Only our character keys are touched. Keep stable keyed earned unlocks,
    completed characters and synchronized achievements, not old free grants.
    """
    import mod_hooks
    import mod_unlocks
    from functools import wraps

    original = mod_hooks.profile_loaded
    if getattr(original, "_five_ds_recruitment", False):
        return

    @wraps(original)
    def profile_loaded(profile):
        eligible = set(profile.get("unlocked", [0, 1]))
        cache = set(profile.get("mod_unlocked") or [])
        earned = set(profile.get("five_ds_pack_recruited") or []) & set(DECKS)
        won = set(profile.get("won_as") or [])
        for key in DECKS:
            cid = mod_hooks.CHARACTER_KEYS.get(key)
            if cid is None or cid not in content.PLAYABLE_IDS:
                continue
            rule = content.PROGRESSION["unlocks"][str(cid)]
            token = "duelist:" + str(cid)
            achievement = rule.get("achievement")
            qualified = (
                mod_unlocks.metric_value(rule["metric"], profile) >= rule["target"]
                or achievement in (profile.get("synced_achievements") or [])
            )
            if qualified or cid in won or key in earned:
                earned.add(key)
                eligible.add(cid)
                cache.add(token)
            else:
                eligible.discard(cid)
                cache.discard(token)
        profile["unlocked"] = sorted(eligible)
        profile["mod_unlocked"] = sorted(cache)
        profile["five_ds_pack_recruited"] = sorted(earned)
        original(profile)

    profile_loaded._five_ds_recruitment = True
    mod_hooks.profile_loaded = profile_loaded


def on_content_loaded(content):
    _DISABLED.clear()
    mask = _active_mask()
    for i, char in enumerate(content.CHARACTERS):
        key = char.get("mod_key")
        if key not in DECKS:
            continue
        if not mask & 2 or any(not (flags & mask) for flags in DECKS[key]["masks"].values()):
            _hide(content, i, char)

    _install_recruitment(content)

def on_cards_installed(game):
    import content
    for i, char in enumerate(content.CHARACTERS):
        key = char.get("mod_key")
        if key in DECKS and key not in _DISABLED:
            if any(cid not in game.BY_ID for cid in DECKS[key]["required"]):
                _hide(content, i, char)

def _selected(run, cards):
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return set()
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected):
        return set()
    found = set()
    for i in set(selected):
        cid = pool[i]
        c = cards.get(cid)
        if isinstance(c, dict):
            alias = c.get("data", {}).get("alias", 0)
            found.add(alias or cid)
    return found

def _gate(ids, gate):
    groups = gate["groups"]
    return all(ids.intersection(group) for group in groups) and len(ids.intersection(gate["count"])) >= gate["minimum"]

def on_relic_allowed(run, key):
    if key not in GATES and key not in FUSIONS:
        return True
    if not _active_mask() & 2:
        return False
    import campaign
    import relic_affinity
    keys = FUSIONS.get(key, [key])
    # Each member must qualify on their own selected deck, not the combined
    # collection. A fusion's requirements must be met by one member too.
    for member in relic_affinity.team(run):
        selected = _selected(member, campaign.BY_ID)
        if all(_gate(selected, GATES[k]) for k in keys):
            return True
    return False
