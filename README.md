# Real Estate Drone Services

A Clarity smart contract for managing drone photography and videography services in real estate. The platform coordinates flight operations, media capture, post-production editing, and final delivery to clients.

Operators create projects with designated pilots, property locations, and scheduled flight dates. The workflow progresses from planning to active flight status, where media files (photos and videos) are captured and logged with their resolution and duration details. Each media item stores both the original capture hash and edited version hash once post-production is complete.

The contract enforces operator authorization - only the assigned pilot can update their project status and add media files. Projects track total media count and maintain delivery packages with hash references for client verification. This provides real estate agents with immutable proof of service delivery and media authenticity.
