# Spanish Tone Guide — variants, register, regionalisms

## The variant matrix

| | Neutral LatAm | es-ES | México | Argentina/Uruguay | Colombia |
|---|---|---|---|---|---|
| Address | `usted` (formal) / `tú` (informal) | `tú`/`usted` + `vosotros` | `tú` | **`vos`** | `usted` (even informal) |
| Computer | computadora | ordenador | computadora | computadora | computadora |
| Phone | celular | móvil | celular | celular | celular |
| Car | carro | coche | carro | auto | carro |
| Apartment | departamento | piso | departamento | departamento | apartamento |
| Juice | jugo | zumo | jugo | jugo | jugo |
| Bus | autobús | autobús | camión | colectivo | bus |
| Truck | camión | camión | troca | camión | camión |
| Software update | actualizar | actualizar | actualizar | actualizar | actualizar |
| OK | bien / vale | vale | órale / bien | dale / che | bueno / listo |

**The voseo conjugations (Argentina/Uruguay):**

| Tú form | Vos form |
|---|---|
| tú tienes | vos **tenés** |
| tú puedes | vos **podés** |
| tú eres | vos **sos** |
| tú vienes | vos **venís** |
| tú quieres | vos **querés** |
| hazlo | **hacelo** |
| dilo | **decilo** |

Using `tú tienes` for an Argentine audience reads as translated from English. Using `vos tenés` for Spain reads wrong too.

## Register decision tree

```
Who reads it?
├─ Consumer, young, social, food, gaming → tú imperative
│    "Descarga la app" "Crea tu cuenta" "Pide ahora"
├─ B2B, enterprise, finance, health, legal, government → usted
│    "Solicite una demostración" "Consulte su saldo"
├─ Mixed / unknown audience → Neutral LatAm, tú for UI, usted for email
└─ Argentina/Uruguay specifically → vos, everywhere
```

**Product-UI convention that works globally:** tú imperative for consumer (`Conecta tu banco`), usted for enterprise (`Conecte su empresa`). Never mix inside one screen.

**Email greeting by register:**
- Formal: `Estimada Sra. López:` / `Estimado Sr. García:` (colon, not comma)
- Semi-formal: `Hola Ana:` or `Buenos días, Ana:`
- Informal: `¡Hola Ana!`

## Regionalisms to avoid in neutral copy

| Avoid | Why | Neutral replacement |
|---|---|---|
| `vale` (Spain) | instantly Spanish | `de acuerdo` / `listo` |
| `che`, `bárbaro` (AR) | Argentine | — |
| `órale`, `neta`, `wey` (MX) | very Mexican | — |
| `pana`, `chévere` (VE/CO) | regional | `genial` / `perfecto` |
| `coño`, `joder` (ES) | profanity, Spain-only | — |
| `plata` for money (southern Cone) | regional | `dinero` |
| `carro` vs `auto` | split | either is fine neutral; pick one |
| `computadora` vs `ordenador` | split | `computadora` for LatAm-first |

## Words that differ in meaning by region (careful!)

| Word | Spain | LatAm | Safe neutral |
|---|---|---|---|
| `ordenador` | computer | — (understood) | `computadora` |
| `presentar` | to introduce someone | to submit (a form) | be explicit: `presentar un formulario` is clear both ways |
| `fresa` | strawberry | rude person (MX) | context-dependent — avoid slang usage |
| `concha` | shell | severe insult (AR) | never use casually |
| `coger` | to catch/grab | sexual connotation (most of LatAm) | `tomar`, `agarrar`, `obtener` |
| `piqueta`/`carajo` | mild | varies | avoid |
| `regalía` vs `regalo` | — | regalía = royalty payment | `regalo` = gift everywhere |

**`coger` is the classic trap.** In Spain it's completely neutral ("coger el autobús"). In most of Latin America it's vulgar. Neutral choice: **`tomar`** ("tomar el autobús") — understood and inoffensive everywhere.

## Spelling conventions

| | Spain (RAE) | LatAm (also RAE) |
|---|---|---|
| `guion` / `guión` | both OK, `guión` common | `guión` |
| `sólo` (adverb) | RAE now says `solo` without accent | `solo` |
| `leísmo` (`le vi`) | common in Spain, accepted | prefer `lo vi` |
| `verbo+gerundio` (`estoy haciendo`) | standard | standard |

RAE rules apply everywhere — LatAm isn't "looser". The differences are vocabulary and pronouns, not spelling rules.

## Accent-mark traps (the #1 visible error)

| Correct | Wrong | Note |
|---|---|---|
| `sí` (yes / myself) | `si` (if) | |
| `qué` (what, exclam) | `que` (that, than) | |
| `él` (he) | `el` (the) | |
| `mí` (me) | `mi` (my) | |
| `tú` (you) | `tu` (your) | |
| `más` (more) | `mas` (but, archaic) | |
| `aún` (still) | `aun` (even) | |
| `solo` / `sólo` | — | no accent needed post-2010 |
| `este` (this) | `esté` (subjunctive of estar) | |
| `tu` vs `tú` in the same sentence | — | always re-read possessives vs pronouns |

## Sentence rhythm

- Spanish runs **longer than English** — 1.5× length is normal for translation. Don't force English brevity; do cut redundancy.
- Prefer **active voice**: "Guardamos tus datos" not "Tus datos serán guardados"
- Question without inversion is fine: `¿Puedo ayudarte?` (not `¿Puedo yo ayudarte?`)
- Use the **personal `a`**: `¿Ves a María?` (mandatory when the object is a person)
- Gerund overuse (`estoy haciendo, estoy viendo, estoy pensando`) — English does this, Spanish prefers the simple present: `Hago`, `Veo`, `Pienso`
