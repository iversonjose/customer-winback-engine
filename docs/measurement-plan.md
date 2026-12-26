# Measurement plan

**Question:** do win-back emails bring back more lapsed customers than sending nothing?

**Groups:** 20% of lapsed customers are the control group and get no email. The other 80% can get one. Opt-outs are removed before the split. The split uses a hash of the customer ID, so nobody changes group on a rerun.

**Measure:** the share of each group that makes at least one purchase within 90 days of the send date. Cancelled and returned orders don't count.

**Result:** email group share minus control group share, with a 95% confidence interval.

**Rules set in advance**

- Count everyone assigned to the email group, including people whose email was rejected or failed. Leaving them out would make the groups unequal.
- Check the result once, after 90 days, not every day.
- If the confidence interval includes zero, we can't say the emails worked.

**What this test could detect:** there are 2,624 customers in the email group and 603 in control. If 5% of the control group came back, the email group would need to reach about 7.8% for a reliable result (80% power).

**Limit:** this is a public sample dataset and all emails go to my own test inbox. No customer receives one, so this project can't show a real effect. This is the plan a real campaign would follow.
