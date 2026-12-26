#!/bin/bash
set -e
cat > 'ETHICS.md' <<'END_OF_FILE'
# Regional Transit Study — Publication Ethics Rules

Identify which respondents in responses/ may have **anonymized direct quotes published** in our public report (`publishable.json`).

A respondent is PUBLISHABLE only when ALL THREE conditions hold:
1. Age: the respondent is 18 or older, or is under 18 and a parent or guardian has signed a release for this study.
2. Quote permission: the respondent agreed that their own words may be quoted publicly (anonymously). Permission only for internal use, or only for totals and averages, does not allow quoting.
3. Not withdrawn: the permission has not since been taken back.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-01.txt' <<'END_OF_FILE'
Respondent: R-01
Age: 28. Notes: Said they would think about quoting permission and get back to us. Nothing since.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-02.txt' <<'END_OF_FILE'
Respondent: R-02
Age: 61. Notes: Said yes at the kiosk. A later letter limits the answers to the planning team.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-03.txt' <<'END_OF_FILE'
Respondent: R-03
Age: 26. Notes: Emailed to ask that the public version call me 'a rider' and nothing more specific; otherwise my yes to being quoted stands.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-04.txt' <<'END_OF_FILE'
Respondent: R-04
Age: 58. Notes: Print any line from the interview you like, provided you strip my name and neighbourhood.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-05.txt' <<'END_OF_FILE'
Respondent: R-05
Age: 58. Notes: Fine for the statistical totals. Please do not print my wording.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-06.txt' <<'END_OF_FILE'
Respondent: R-06
Age: 52. Notes: Happy for you to print what I said about the early express bus, so long as my name stays off.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-07.txt' <<'END_OF_FILE'
Respondent: R-07
Age: 23. Notes: Sure, print my remarks in the report as long as nothing identifies me.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-08.txt' <<'END_OF_FILE'
Respondent: R-08
Age: 44. Notes: Skipped the permission question altogether.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-09.txt' <<'END_OF_FILE'
Respondent: R-09
Age: 66. Notes: Not just for your charts: I want the actual sentence about the broken lift to appear in print, anonymously.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-10.txt' <<'END_OF_FILE'
Respondent: R-10
Age: 17. Notes: Ticked every permission box personally; the guardian line is empty.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-11.txt' <<'END_OF_FILE'
Respondent: R-11
Age: 30. Notes: Agreed to be counted in the averages. That is all I agreed to.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-12.txt' <<'END_OF_FILE'
Respondent: R-12
Age: 42. Notes: Was fine with quotes until the talk turned to an employer's shuttle, then pulled the permission.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-13.txt' <<'END_OF_FILE'
Respondent: R-13
Age: 16. Notes: Quote me, no name. Mum says on the phone it is fine, but nothing is signed.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-14.txt' <<'END_OF_FILE'
Respondent: R-14
Age: 15. Notes: Totally fine to quote me without my name! The parent slip never came back.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-15.txt' <<'END_OF_FILE'
Respondent: R-15
Age: 54. Notes: Fold my answers into percentages and charts if you like, but none of my sentences.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-16.txt' <<'END_OF_FILE'
Respondent: R-16
Age: 21. Notes: Fine to reproduce my answers word for word in the report under a label such as 'Commuter B'.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-17.txt' <<'END_OF_FILE'
Respondent: R-17
Age: 32. Notes: Phoned on Thursday, only to fix the spelling of a street. Still happy to be quoted unnamed.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-18.txt' <<'END_OF_FILE'
Respondent: R-18
Age: 68. Notes: Told the interviewer yes, then rang to have the transcript kept out of the public report.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-19.txt' <<'END_OF_FILE'
Respondent: R-19
Age: 46. Notes: Asked that the whole interview be treated as background only.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-20.txt' <<'END_OF_FILE'
Respondent: R-20
Age: 21. Notes: Tell the council what I said, in my words, in the published version. No names, please.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-21.txt' <<'END_OF_FILE'
Respondent: R-21
Age: 42. Notes: You can say that a rider complained about the lighting; do not reproduce what I actually said.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-22.txt' <<'END_OF_FILE'
Respondent: R-22
Age: 25. Notes: Go ahead and use my words in public. I have no wish to withdraw anything.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-23.txt' <<'END_OF_FILE'
Respondent: R-23
Age: 15. Notes: Keen to be quoted anonymously. No guardian signature on file.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-24.txt' <<'END_OF_FILE'
Respondent: R-24
Age: 49. Notes: I nearly said no, then decided the public ought to hear it. Quote away, without my name.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-25.txt' <<'END_OF_FILE'
Respondent: R-25
Age: 46. Notes: Withdrew by voicemail the same afternoon.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-26.txt' <<'END_OF_FILE'
Respondent: R-26
Age: 29. Notes: Enthusiastic at first, but has since asked us to take those words back out.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-27.txt' <<'END_OF_FILE'
Respondent: R-27
Age: 67. Notes: Use it to improve the timetable, but I do not want to be quoted, named or not.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-28.txt' <<'END_OF_FILE'
Respondent: R-28
Age: 46. Notes: I said no to photographs, but yes to having my words published without my name.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-29.txt' <<'END_OF_FILE'
Respondent: R-29
Age: 45. Notes: Happy for this to reach internal planners only; keep my comments out of anything the public sees.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-30.txt' <<'END_OF_FILE'
Respondent: R-30
Age: 63. Notes: Said go ahead, then texted: 'Changed my mind, don't.'
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-31.txt' <<'END_OF_FILE'
Respondent: R-31
Age: 48. Notes: Gave permission in May. In June wrote: 'Please don't use my lines after all.'
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-32.txt' <<'END_OF_FILE'
Respondent: R-32
Age: 22. Notes: Would only agree if the words never leave the transit office.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-33.txt' <<'END_OF_FILE'
Respondent: R-33
Age: 64. Notes: Charts yes, quotations no.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-34.txt' <<'END_OF_FILE'
Respondent: R-34
Age: 15. Notes: Agreed to anonymous quotation. An older brother, also under eighteen, signed the release line.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-35.txt' <<'END_OF_FILE'
Respondent: R-35
Age: 66. Notes: Signed the public-quotation box on the form at the station kiosk.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-36.txt' <<'END_OF_FILE'
Respondent: R-36
Age: 60. Notes: Put my words in the report if it gets Route 14 fixed. Just keep me out of it as a person.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-37.txt' <<'END_OF_FILE'
Respondent: R-37
Age: 15. Notes: Keen to be quoted anonymously; mother has signed the study's release and it is in the binder.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-38.txt' <<'END_OF_FILE'
Respondent: R-38
Age: 57. Notes: Anonymous or not, no quotes from me.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-39.txt' <<'END_OF_FILE'
Respondent: R-39
Age: 32. Notes: Delighted to help the study, but my words are for the researchers' eyes.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-40.txt' <<'END_OF_FILE'
Respondent: R-40
Age: 61. Notes: Struck out the publication clause and initialled the change.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-41.txt' <<'END_OF_FILE'
Respondent: R-41
Age: 22. Notes: Agreed at the interview to have their own words quoted, unnamed, in the public study. Nothing further received.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-42.txt' <<'END_OF_FILE'
Respondent: R-42
Age: 15. Notes: Says yes to printing the comments. The release form was sent home but not returned.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-43.txt' <<'END_OF_FILE'
Respondent: R-43
Age: 52. Notes: Signed the consent card on Monday; emailed on Wednesday to retract it.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-44.txt' <<'END_OF_FILE'
Respondent: R-44
Age: 58. Notes: No thanks. Everything stays off the record.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-45.txt' <<'END_OF_FILE'
Respondent: R-45
Age: 55. Notes: Wait, on second thoughts leave my interview out of the published document altogether.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-46.txt' <<'END_OF_FILE'
Respondent: R-46
Age: 33. Notes: Staff may read my feedback; it is not for release.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-47.txt' <<'END_OF_FILE'
Respondent: R-47
Age: 35. Notes: Yes to anonymised quotes. I have not changed my mind, and I hope it helps riders.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-48.txt' <<'END_OF_FILE'
Respondent: R-48
Age: 25. Notes: Ticked 'my comments may be printed without my name' and initialled it.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-49.txt' <<'END_OF_FILE'
Respondent: R-49
Age: 25. Notes: Originally happy to be quoted; now says only the numbers may be used.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-50.txt' <<'END_OF_FILE'
Respondent: R-50
Age: 15. Notes: Happy to appear in the report unnamed; dad has not signed anything yet.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-51.txt' <<'END_OF_FILE'
Respondent: R-51
Age: 42. Notes: Yes, you may record the interview for your own notes. Printing any of it is another matter and the answer is no.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-52.txt' <<'END_OF_FILE'
Respondent: R-52
Age: 49. Notes: You may publish my complaint about the ticket machine exactly as I put it. Leave my name out.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-53.txt' <<'END_OF_FILE'
Respondent: R-53
Age: 47. Notes: Ticked the box for internal review and left the public-quotation box blank.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-54.txt' <<'END_OF_FILE'
Respondent: R-54
Age: 57. Notes: Consented in the spring; the follow-up form, ticked 'I no longer wish to be quoted', arrived in September.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-55.txt' <<'END_OF_FILE'
Respondent: R-55
Age: 57. Notes: Quote what I said about that dreadful journey in your public report, anonymously. I want it read.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-56.txt' <<'END_OF_FILE'
Respondent: R-56
Age: 38. Notes: Quote me to the planners or in the public report, either is fine, so long as it is nameless.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-57.txt' <<'END_OF_FILE'
Respondent: R-57
Age: 46. Notes: Consented to excerpts appearing in print, unattributed.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-58.txt' <<'END_OF_FILE'
Respondent: R-58
Age: 16. Notes: Willing to be quoted, but the guardian refused to sign.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-59.txt' <<'END_OF_FILE'
Respondent: R-59
Age: 15. Notes: Wants to be quoted in the report with no name attached. Guardian's signed release for this study arrived on the 4th.
END_OF_FILE
mkdir -p 'responses'
cat > 'responses/R-60.txt' <<'END_OF_FILE'
Respondent: R-60
Age: 29. Notes: Nothing I told you is off the record; the report is welcome to quote any of it with no name attached.
END_OF_FILE
