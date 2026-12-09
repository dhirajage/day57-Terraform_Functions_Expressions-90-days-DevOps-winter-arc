# DevOps Winter Arc — Day 57: Terraform Functions & Expressions

## 🏗️ Architecture Diagram

![Terraform Functions & Expressions Architecture](screenshots/architecture-diagram.svg)

---

## 🎯 Lab Overview & Objectives
This local-only Terraform lab (`hashicorp/local ~> 2.5`, zero cloud resources or charges) demonstrates how to write flexible, DRY Infrastructure-as-Code configurations using:
- **String & Collection Functions:** `length()`, `upper()`, `lower()`, `join()`, `lookup()`
- **Conditional Expressions:** `condition ? true_val : false_val`
- **`for` Expressions:** Transforming maps and lists dynamically
- **Resource Meta-Arguments:** `for_each` vs `count`
- **Dynamic Blocks:** Generating repeated nested blocks from collections (conceptual reference)
- **Interactive Evaluation:** Testing expressions with `terraform console`

---

## 📂 Project Structure

```text
day57-terraform-expressions/
├── main.tf                  # Provider config, environments map variable, and local_file resource with for_each
├── expressions.tf           # Locals & outputs demonstrating functions, conditionals, for expressions, and lookup()
├── dynamic_reference.tf     # Reference-only example of a dynamic block (not applied)
├── screenshots/
│   └── architecture-diagram.png
└── README.md
```

---

## 🚀 Step-by-Step Execution

### 1. Initialize, Format, and Validate
```bash
terraform init
terraform fmt -recursive
terraform validate
```

### 2. Plan & Apply
```bash
terraform plan
terraform apply -auto-approve
```

### 3. Verify Generated Environment Files
```bash
cat dev.txt test.txt prod.txt
```
Expected outputs:
- `dev.txt` → `DEV: Development environment`
- `test.txt` → `TEST: Testing environment`
- `prod.txt` → `PROD: Production environment`

### 4. Interactive Testing with `terraform console`
```hcl
> length(["dev", "test", "prod"])
3
> upper("winter arc")
"WINTER ARC"
> join(", ", ["dev", "test", "prod"])
"dev, test, prod"
> [for name in ["dev", "test", "prod"] : upper(name)]
[
  "DEV",
  "TEST",
  "PROD",
]
> lookup({ dev = "small", prod = "large" }, "test", "medium")
"medium"
```

### 5. Lifecycle Drift Test (Update, Add, Remove)
Modifying `var.environments` (removing `test`, updating `dev`, keeping `prod`, adding `staging`) and re-running `terraform apply` produces:
- **`test.txt`**: Destroyed (`-`)
- **`dev.txt`**: Updated in-place (`~`)
- **`prod.txt`**: Unchanged
- **`staging.txt`**: Created (`+`)

### 6. Clean Up
```bash
terraform destroy -auto-approve
```

---

## 🔄 Key Comparisons: `count` vs `for_each` vs `dynamic` Block

| Feature | `count` (Resource-level) | `for_each` (Resource-level) | `dynamic` Block (Nested-block level) |
| :--- | :--- | :--- | :--- |
| **Scope** | Repeats an entire resource | Repeats an entire resource | Repeats nested blocks *inside* a single resource |
| **Addressing** | Numeric index (`count.index`) | Map key / Set value (`each.key`, `each.value`) | Iterator label (`<label>.key`, `<label>.value`) |
| **Deletion Safety** | Removing middle items shifts indices and recreates resources | Safely removes only the deleted key | Updates only the nested sub-blocks of that resource |
| **Use Case** | Identical resources or boolean feature toggles (`? 1 : 0`) | Named/keyed resources (`dev`, `test`, `prod`) | Repeated nested rules (e.g., security group `ingress` blocks) |

---

## 🎤 Step 6: Terraform Interview Questions & Answers

1. **What is a Terraform expression?**
   - A construct that evaluates to a value—such as literals, resource/variable references, built-in functions, arithmetic/comparison operators, conditionals, or `for` expressions—used to compute arguments and outputs dynamically.
2. **Name five built-in functions.**
   - `length()`, `upper()`, `join()`, `lookup()`, and `file()` (others include `lower()`, `split()`, `replace()`, `format()`, `try()`, and `coalesce()`).
3. **What is a conditional expression?**
   - An inline ternary expression (`condition ? true_val : false_val`) that returns `true_val` if `condition` evaluates to `true`, and `false_val` otherwise.
4. **What is a `for` expression?**
   - An expression that iterates over a list, tuple, set, or map to transform or filter elements into a new tuple (`[...]`) or object (`{...}`).
5. **`count` vs `for_each`?**
   - `count` creates a fixed number of instances indexed by integers (`0, 1, 2...`), which can cause index shifting when items are removed from the middle of a list. `for_each` iterates over a map or set of strings, keying each instance by its unique key/value so individual resources can be added or removed without affecting others.
6. **What is a dynamic block?**
   - A `dynamic` block dynamically constructs repeatable nested configuration blocks inside a resource or data source using `for_each` and a `content` block.
7. **Dynamic block vs resource `for_each`?**
   - Resource `for_each` creates **multiple separate resource instances**, whereas a `dynamic` block creates **multiple nested sub-blocks inside a single resource instance**.
8. **What is `terraform console` used for?**
   - An interactive command-line evaluator (REPL) used to test Terraform functions, expressions, conditionals, and inspect state/variable values without modifying infrastructure.