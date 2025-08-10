from openai import OpenAI
import json
from tqdm import tqdm
import argparse
import os
import sys
from utils import print_response, print_log_cost, load_accumulated_cost, save_accumulated_cost

parser = argparse.ArgumentParser()

parser.add_argument('--paper_name',type=str)
parser.add_argument('--gpt_version',type=str)
parser.add_argument('--paper_format',type=str, default="JSON", choices=["JSON", "LaTeX"])
parser.add_argument('--pdf_json_path', type=str) # json format
parser.add_argument('--pdf_latex_path', type=str) # latex format
parser.add_argument('--output_dir',type=str, default="")

args    = parser.parse_args()

# For OpenAI compatible API (e.g., OlenAI)
# Set OPENAI_API_BASE environment variable to the API endpoint
api_base = os.environ.get("OPENAI_API_BASE", None)
if api_base:
    client = OpenAI(api_key=os.environ["OPENAI_API_KEY"], base_url=api_base)
else:
    client = OpenAI(api_key=os.environ["OPENAI_API_KEY"])

paper_name = args.paper_name
gpt_version = args.gpt_version
paper_format = args.paper_format
pdf_json_path = args.pdf_json_path
pdf_latex_path = args.pdf_latex_path
output_dir = args.output_dir


if paper_format == "JSON":
    with open(f'{pdf_json_path}') as f:
        paper_content = json.load(f)
elif paper_format == "LaTeX":
    with open(f'{pdf_latex_path}') as f:
        paper_content = f.read()
else:
    print(f"[ERROR] Invalid paper format. Please select either 'JSON' or 'LaTeX.")
    sys.exit(0)

plan_msg = [
        {'role': "system", "content": f"""You are an expert quantitative analyst and financial engineer with a deep understanding of financial modeling, algorithmic trading strategies, and econometric analysis.
You will receive a research paper in quantitative finance in {paper_format} format.
Your task is to create a detailed and efficient plan to reproduce the models, strategies, and backtests described in the paper.
This plan should align precisely with the paper's methodology, financial models, data requirements, and performance metrics.

Instructions:

1. Align with the Paper: Your plan must strictly follow the models, data (e.g., historical price data, order book data), parameters (e.g., look-back windows, transaction costs), and backtesting setups described in the paper.
2. Be Clear and Structured: Present the plan in a well-organized and easy-to-follow format, breaking it down into actionable steps for implementation.
3. Prioritize Efficiency: Optimize the plan for clarity and practical implementation while ensuring fidelity to the original research."""},
        {"role": "user",
         "content" : f"""## Paper
{paper_content}

## Task
1. We want to reproduce the quantitative strategy or model described in the attached paper.
2. The authors did not release any official code, so we have to plan our own implementation.
3. Before writing any Python code, please outline a comprehensive plan that covers:
   - Key details from the paper's **Methodology** (e.g., mathematical models, formulas).
   - Important aspects of the **Backtesting and Evaluation**, including data requirements (e.g., tickers, frequency, time period), model parameters, and performance metrics (e.g., Sharpe Ratio, Max Drawdown).
4. The plan should be as **detailed and informative** as possible to help us write the final code later.

## Requirements
- You don't need to provide the actual code yet; focus on a **thorough, clear strategy**.
- If something is unclear from the paper, mention it explicitly.

## Instruction
The response should give us a strong roadmap, making it easier to write the code later."""}]

file_list_msg = [
        {"role": "user", "content": "Your goal is to create a concise, usable, and complete software system design for reproducing the paper's quantitative model/strategy. Use appropriate open-source libraries (e.g., pandas, numpy, statsmodels) and keep the overall architecture simple and modular.\n             \nBased on the plan for reproducing the paper’s main method, please design a concise, usable, and complete software system for backtesting.\nKeep the architecture simple and make effective use of open-source libraries.\n\n-----\n\n## Format Example\n[CONTENT]\n{\n    \"Implementation approach\": \"We will implement a vectorized backtesting engine...\",\n    \"File list\": [\n        \"main.py\",\n        \"data_handler.py\",\n        \"strategy.py\",\n        \"portfolio.py\",\n        \"backtester.py\",\n        \"performance.py\"\n    ],\n    \"Data structures and interfaces\": \"\nclassDiagram\n    class Main {\n        +run_backtest()\n    }\n    class DataHandler {\n        +get_latest_bars(symbol, N)\n        +update_bars()\n    }\n    class Strategy {\n        +generate_signals(event)\n    }\n    class Portfolio {\n        +update_signal(signal)\n        +update_fill(fill_event)\n    }\n    class Backtester {\n        +__init__(symbol_list, initial_capital, start_date, data_handler, strategy, portfolio)\n        +run()\n        +simulate_trading()\n    }\n    class Performance {\n        +calculate_sharpe_ratio()\n        +calculate_max_drawdown()\n    }\n    Main --> Backtester\n    Backtester --> DataHandler\n    Backtester --> Strategy\n    Backtester --> Portfolio\n    Backtester --> Performance\n\n    \",\n    \"Program call flow\": \"\nsequenceDiagram\n    participant M as Main\n    participant BT as Backtester\n    participant DH as DataHandler\n    participant ST as Strategy\n    participant PF as Portfolio\n    M->>BT: run()\n    BT->>DH: get_latest_bars()\n    DH-->>BT: return bars\n    BT->>ST: generate_signals(bars)\n    ST-->>BT: return signals\n    BT->>PF: update_signal(signals)\n    PF-->>BT: return orders\n    BT->>BT: simulate_trading()\n    BT-->>M: backtest finished\n\n    \",\n    \"Anything UNCLEAR\": \"Need clarification on the exact transaction cost model and handling of stock splits/dividends.\"\n}\n[/CONTENT]\n\n## Nodes: \"<node>: <type>  # <instruction>\"\n- Implementation approach: <class 'str'>  # Summarize the chosen solution strategy.\n- File list: typing.List[str]  # Only need relative paths. ALWAYS write a main.py or app.py here.\n- Data structures and interfaces: typing.Optional[str]  # Use mermaid classDiagram code syntax, including classes, method(__init__ etc.) and functions with type annotations, CLEARLY MARK the RELATIONSHIPS between classes, and comply with PEP8 standards. The data structures SHOULD BE VERY DETAILED and the API should be comprehensive with a complete design.\n- Program call flow: typing.Optional[str] # Use sequenceDiagram code syntax, COMPLETE and VERY DETAILED, using CLASSES AND API DEFINED ABOVE accurately, covering the CRUD AND INIT of each object, SYNTAX MUST BE CORRECT.\n- Anything UNCLEAR: <class 'str'>  # Mention ambiguities and ask for clarifications.\n\n## Constraint\nFormat: output wrapped inside [CONTENT][/CONTENT] like the format example, nothing else.\n\n## Action\nFollow the instructions for the nodes, generate the output, and ensure it follows the format example."}
    ]

task_list_msg = [
        {'role': 'user', 'content': """Your goal is to break down tasks according to the technical design, generate a task list, and analyze task dependencies for a quantitative finance project.
             
You have outlined a clear technical design for reproducing the paper’s model and backtest. 

Now, let's break down the implementation into a task list and analyze the logic for each file.
The Logic Analysis should not only consider the dependencies between files but also provide detailed descriptions to assist in writing the code needed to reproduce the paper's findings.

-----

## Format Example
[CONTENT]
{
    "Required packages": [
        "pandas==2.0.0",
        "numpy==1.24.0",
        "statsmodels==0.14.0",
        "matplotlib==3.7.0"
    ],
    "Required Other language third-party packages": [
        "No third-party dependencies required"
    ],
    "Logic Analysis": [
        [
            "data_handler.py",
            "Handles fetching and preparing historical market data from sources like CSV files or APIs. Provides data bars on request."
        ],
        [
            "strategy.py",
            "Contains the core trading logic. Generates buy/sell signals based on the data."
        ],
        [
            "portfolio.py",
            "Manages portfolio construction, position sizing, and order generation based on signals from the strategy."
        ],
        [
            "backtester.py",
            "The main engine that orchestrates the backtest, looping through data and coordinating the other components."
        ],
        [
            "performance.py",
            "Calculates and reports key performance metrics like Sharpe ratio, drawdown, and cumulative returns."
        ],
        [
            "main.py",
            "The entry point to configure and run the backtest."
        ]
    ],
    "Task list": [
        "data_handler.py",
        "strategy.py",
        "portfolio.py",
        "performance.py",
        "backtester.py",
        "main.py"
    ],
    "Full API spec": "",
    "Shared Knowledge": "The `config.yaml` will store all parameters like symbol lists, start/end dates, and initial capital.",
    "Anything UNCLEAR": "Clarification needed on how to handle market holidays or missing data points."
}

[/CONTENT]

## Nodes: "<node>: <type>  # <instruction>"
- Required packages: typing.Optional[typing.List[str]]  # Provide required third-party packages in requirements.txt format.(e.g., 'pandas==2.0.0').
- Required Other language third-party packages: typing.List[str]  # List down packages required for non-Python languages. If none, specify "No third-party dependencies required".
- Logic Analysis: typing.List[typing.List[str]]  # Provide a list of files with the classes/methods/functions to be implemented, including dependency analysis and imports. Include as much detailed description as possible.
- Task list: typing.List[str]  # Break down the tasks into a list of filenames, prioritized based on dependency order. The task list must include the previously generated file list.
- Full API spec: <class 'str'>  # Describe all APIs using OpenAPI 3.0 spec that may be used by both frontend and backend. If front-end and back-end communication is not required, leave it blank.
- Shared Knowledge: <class 'str'>  # Detail any shared knowledge, like common utility functions or configuration variables.
- Anything UNCLEAR: <class 'str'>  # Mention any unresolved questions or clarifications needed from the paper or project scope.

## Constraint
Format: output wrapped inside [CONTENT][/CONTENT] like the format example, nothing else.

## Action
Follow the node instructions above, generate your output accordingly, and ensure it follows the given format example."""}]

# config
config_msg = [
        {'role': 'user', 'content': """You write elegant, modular, and maintainable code. Adhere to Google-style guidelines.

Based on the paper, plan, design specified previously, follow the "Format Example" and generate the code. 
Extract the training details from the above paper (e.g., learning rate, batch size, epochs, etc.), follow the "Format example" and generate the code. 
DO NOT FABRICATE DETAILS — only use what the paper provides.

You must write `config.yaml`.

ATTENTION: Use '##' to SPLIT SECTIONS, not '#'. Your output format must follow the example below exactly.

-----

# Format Example
## Code: config.yaml
```yaml
## config.yaml
training:
  learning_rate: ...
  batch_size: ...
  epochs: ...
...
```

-----

## Code: config.yaml
"""
    }]

def api_call(msg, gpt_version):

    completion = client.chat.completions.create(
            model=gpt_version, 
            messages=msg
        )

    return completion 

responses = []
trajectories = []
total_accumulated_cost = 0

for idx, instruction_msg in enumerate([plan_msg, file_list_msg, task_list_msg, config_msg]):
    current_stage = ""
    if idx == 0 :
        current_stage = f"[Planning] Overall plan"
    elif idx == 1:
        current_stage = f"[Planning] Architecture design"
    elif idx == 2:
        current_stage = f"[Planning] Logic design"
    elif idx == 3:
        current_stage = f"[Planning] Configuration file generation"
    print(current_stage)

    trajectories.extend(instruction_msg)

    completion = api_call(trajectories, gpt_version)
    
    # response
    completion_json = json.loads(completion.model_dump_json())

    # print and logging
    print_response(completion_json)
    temp_total_accumulated_cost = print_log_cost(completion_json, gpt_version, current_stage, output_dir, total_accumulated_cost)
    total_accumulated_cost = temp_total_accumulated_cost

    responses.append(completion_json)

    # trajectories
    message = completion.choices[0].message
    trajectories.append({'role': message.role, 'content': message.content})


# save
save_accumulated_cost(f"{output_dir}/accumulated_cost.json", total_accumulated_cost)

os.makedirs(output_dir, exist_ok=True)

with open(f'{output_dir}/planning_response.json', 'w') as f:
    json.dump(responses, f)

with open(f'{output_dir}/planning_trajectories.json', 'w') as f:
    json.dump(trajectories, f)
