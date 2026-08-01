

# Bot Resistance

Bot Resistance adds research that improves the survivability of construction
and logistic robots. Every resistance has three tiers.

[![latest tag](https://badgen.net/github/tag/Yilmas/bot-resistance)](https://badgen.net/github/tag/Yilmas/bot-resistance)

## Research

| Damage type | Availability | Tier I | Tier II | Tier III |
|---|---|---:|---:|---:|
| Physical | Base game | 1/25% | 3/65% | 6/95% |
| Fire | Base game | 0/25% | 1/65% | 3/95% |
| Electric | Space Age, Fulgora | 2/25% | 5/65% | 10/95% |
| Acid | Space Age, Gleba | 1/25% | 3/65% | 6/95% |
| Explosion | Optional startup setting | 10/25% | 30/65% | 60/95% |
_values are subject to change with more testing._

Every first tier requires Robotics and a damage-specific technology. Later
tiers use progressively more advanced science. Physical III, Fire III, and
optional Explosion III require Space science. With Space Age active, Fire III
also requires Metallurgic science. Electric and Acid require their respective
planetary science packs at every tier.

## Settings

- **Enable Explosion resistance research** is a startup setting and is disabled
  by default. 
- **Bot resistance damage debug** is a per-player setting. It prints detailed
  damage calculations for robots belonging to that player's force.

## Damage behavior

Resistance is applied to Factorio's final damage after native prototype
resistance:
```text
applied damage = max(0, final damage - flat reduction)
                 × (1 - percentage / 100)
```
## Compatibility

Mods that replace worker robots with different entity types are not affected.
Other mods that alter final damage or robot health during the same damage event
may change the observed result.

## License

Bot Resistance is available under the MIT License.
