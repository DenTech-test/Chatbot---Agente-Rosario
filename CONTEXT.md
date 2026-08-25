# Current Project

## What we are building
An n8n system (made up of several workflows) to manage the schedule of a dental clinic's dentists. When patients write via WhatsApp, the agent books, cancels, or reschedules appointments, and answers questions about hours, treatments, and availability. It integrates with a custom database that serves as the source of truth for the schedule. Dentists also interact with the system, but as "administrators": they can check their own schedule (e.g. "how many whitening treatments do I have today?", "when am I seeing so-and-so again?") and request bulk rescheduling.

## What good looks like
The agent correctly performs all scheduling tasks (booking, cancelling, rescheduling), always checking the database live before confirming a time slot, never inventing availability. It speaks Argentine Spanish, with a tone specific to the clinic (not generic). It resolves most inquiries without human intervention, and when a dentistry-specific topic comes up that it can't handle, it hands the conversation off directly to the relevant dentist. It correctly distinguishes between patients and dentists (administrators), giving each the responses and actions appropriate to them.

## What to avoid
The agent sounding generic, both in tone and in how it interacts. Getting stuck or not knowing what to do when it doesn't understand a message. Not knowing where to route an inquiry it can't resolve. Giving patients incorrect information (e.g. confirming a time slot without checking it live against the database).