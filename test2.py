import torch

history = [{"role": "system", "content": "你是一个乐于助人的助手。"}]

def chat(user_text, max_new_tokens=512):
    history.append({"role": "user", "content": user_text})
    prompt = tokenizer.apply_chat_template(history, tokenize=False, add_generation_prompt=True)
    inputs = tokenizer(prompt, return_tensors="pt").to(model.device)

    with torch.no_grad():
        outputs = model.generate(
            **inputs,
            max_new_tokens=max_new_tokens,
            do_sample=True,
            temperature=0.7,
            top_p=0.9,
        )

    reply = tokenizer.decode(outputs[0][inputs.input_ids.shape[1]:], skip_special_tokens=True)
    history.append({"role": "assistant", "content": reply})
    return reply

# 试试多轮
print(chat("用三句话介绍一下 JupyterLab"))
