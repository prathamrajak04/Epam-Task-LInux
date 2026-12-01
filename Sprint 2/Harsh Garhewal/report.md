## Sprint Report – Harsh Garhewal

During this sprint, I focused on building and improving the core AI layer of Lumora. I transitioned the existing workflow towards a more lightweight and modular architecture using LangGraph, with the aim of reducing response latency and improving maintainability.

I established the project structure, defined the LumiState and ChatInput schemas, and implemented input validation and conditional routing logic to manage the flow between different processing nodes. I also worked on response generation, output validation, and the safety fallback structure to improve the reliability of AI-generated responses.

Further, I developed the core AI agent, integrated session-level configurations, and improved response handling. I worked on the FastAPI backend to support real-time communication through WebSockets between the client and the AI layer.

I also refined Lumora's system prompt to better define the AI companion's behaviour, conversational approach, and safety boundaries.

Finally, I integrated the changes from my working branch into the main branch through a pull request. Overall, this sprint helped establish a structured and modular AI architecture, creating a foundation for further optimisation, client integration, and performance benchmarking.

Complete Code till now avaliable on /Harsh_WorkBranch Alternatively with Commits
https://github.com/HarshKulhade/lumora-ai-v1/tree/Harsh_WorkBranch