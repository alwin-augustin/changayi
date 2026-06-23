import json, os

# kicker is the brand wordmark on every frame (consistent app-name branding)
WM = "ചങ്ങായി"
frames = [
  ("f1", "paper", WM, "ദിവസവും<br>ഒരു ചെറിയ കാഴ്ച", "One small observation, every morning.", "cropped/1_today_paper.png"),
  ("f2", "paper", WM, "ഇഷ്ടപ്പെട്ടത്<br>സൂക്ഷിച്ചുവെക്കൂ", "Keep the ones that stay with you.", "cropped/2_stones.png"),
  ("f3", "leaf",  WM, "നിന്റെ<br>വാക്കുകളിൽ", "Your own thoughts, in your own words.", "cropped/4_notes_empty.png"),
  ("f4", "paper", WM, "നിനക്കിഷ്ടമുള്ള<br>പോലെ", "Paper, day, or night.", "cropped/3_themes.png"),
  ("f5", "night", WM, "ഒന്നും പുറത്തേക്കു<br>പോകുന്നില്ല", "Fully private. Always offline.", "cropped/5_today_night.png"),
]

tpl = open("/tmp/psframes/frame.html").read()
# Replace the script block so data is inlined (no hash dependency)
head, _, _ = tpl.partition("<script>")
for name, bg, kicker, headline, sub, shot in frames:
    data = json.dumps({"bg":bg,"kicker":kicker,"headline":headline,"sub":sub,"shot":shot}, ensure_ascii=False)
    script = f"""<script>
  const data = {data};
  document.getElementById("frame").classList.add(data.bg);
  document.getElementById("kicker").textContent = data.kicker;
  document.getElementById("headline").innerHTML = data.headline;
  document.getElementById("sub").textContent = data.sub;
  document.getElementById("shot").src = data.shot;
</script>
</body></html>"""
    open(f"/tmp/psframes/{name}.html","w").write(head + script)
    print("wrote", name+".html")
