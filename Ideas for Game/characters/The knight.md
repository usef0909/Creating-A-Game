# Knight — Armor System

The **Knight's main mechanic** is the ability to equip and rely on armor for protection.

## Armor

The Knight can equip **4 different armor pieces**:

- 🪖 **Helmet**
    
- 🛡️ **Chest Plate**
    
- 👖 **Leggings**
    
- 👢 **Boots**
    

Each armor piece has a **Resistance value from 1–5**.

The maximum total base Resistance is therefore **20**.

> **Example:**  
> `5 Helmet + 5 Chest Plate + 5 Leggings + 5 Boots = 20 Resistance`

### Resistance

Resistance determines how much incoming damage the Knight can withstand before taking damage.

Armor is **not permanently damaged or destroyed**. Instead, an enemy's **Attack Strength** temporarily reduces the armor's Resistance when calculating that attack.

## Attack Strength

Every attack has an **Attack Strength** value.

Attack Strength is applied to the Knight's armor starting with the **armor piece with the highest Resistance**.

If an attack has more Strength than the highest armor piece can absorb, the remaining Strength **overflows into the next-highest armor piece**.

Any armor piece reduced to **0 Resistance** is considered **broken for that attack**.

> **Example:**  
> Armor: `2 / 2 / 2 / 2`  
> Attack Strength: `3`
> 
> `2 → 0` with 1 Strength remaining  
> `2 → 1`
> 
> Effective armor: `0 / 1 / 2 / 2`
> 
> **Effective Resistance = 5**  
> **Broken Pieces = 1**

## Damage Calculation

After Attack Strength has been applied, the Knight's **Effective Resistance** is used to calculate the damage taken.

The system works in two stages:

1. **Effective Resistance acts as a damage threshold.**
    
    - If the incoming damage is less than or equal to the Knight's Effective Resistance, the Knight takes **0 damage**.
        
2. **Damage exceeding the threshold is reduced by a divisor based on the Knight's remaining armor and number of broken pieces.**
    

The divisor is calculated using:

$$
\text{Divisor} =
\max\left(
1,
\frac{\text{Effective Resistance}}{4}
-
\text{Broken Pieces}
\right)
$$

The final damage is:

$$
\text{Damage Taken} =
\min\left(
\text{Damage Dealt},
\frac{
\text{Damage Dealt} - \text{Effective Resistance}
}{
\text{Divisor}
}
\right)
$$

### Important Rules

- Armor Resistance ranges from **1–5 per piece**.
    
- Maximum base Resistance is **20**.
    
- Attack Strength reduces armor starting with the **highest Resistance piece**.
    
- Strength **overflows** into additional armor pieces.
    
- Armor reduced to `0` counts as **broken for that attack**.
    
- The divisor can **never be lower than 1**.
    
- The Knight can **never take more damage than the original attack dealt**.
    
- Armor is recalculated for **each individual attack**; it does not permanently lose Resistance. 