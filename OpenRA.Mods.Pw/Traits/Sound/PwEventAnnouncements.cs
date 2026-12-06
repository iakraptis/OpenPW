#region Copyright & License Information
/*
 * Copyright (c) The OpenPW Developers and Contributors
 * This file is part of OpenPW, which is free software. It is made
 * available to you under the terms of the GNU General Public License
 * as published by the Free Software Foundation, either version 3 of
 * the License, or (at your option) any later version. For more
 * information, see COPYING.
 */
#endregion

using System;
using System.Collections.Generic;
using System.Linq;
using OpenRA.Mods.Common.Traits;
using OpenRA.Primitives;
using OpenRA.Traits;

namespace OpenRA.Mods.Pw.Traits
{
	static class PwEventAnnouncements
	{
		public static void ResearchCompleted(Player owner)
		{
			if (owner != owner.World.LocalPlayer)
				return;

			// JW2_05 entries 29 to 32 are indexed by the owner's race.
			var clip = owner.Faction.InternalName switch
			{
				"primitive" => "ui-29.wav",
				"elf" => "ui-30.wav",
				"tyrano" => "ui-31.wav",
				"demon" => "ui-32.wav",
				_ => null,
			};

			if (clip != null)
				Game.Sound.Play(SoundType.World, clip);
		}

		public static void ConstructionCompleted(Actor worker)
		{
			PlayCompletionVoice(worker, "Built");
		}

		public static void TrainingCompleted(Actor unit)
		{
			PlayCompletionVoice(unit, "Trained");
		}

		static void PlayCompletionVoice(Actor unit, string phrase)
		{
			if (unit.Owner != unit.World.LocalPlayer)
				return;

			// The CHR completion cues are head-relative and independent of actor voice playback.
			var voiceSet = unit.TraitsImplementing<IVoiced>()
				.FirstOrDefault(v => v.HasVoice(unit, phrase))?.VoiceSet;
			if (voiceSet == null)
				return;

			var voices = unit.World.Map.Rules.Voices[voiceSet];
			var clip = voices.VoicePools.Value[phrase].GetNext();
			if (clip != null)
				Game.Sound.Play(SoundType.World, voices.DefaultPrefix + clip + voices.DefaultVariant);
		}
	}

	[TraitLocation(SystemActors.Player)]
	[Desc("The local player's attack alert: when one of its units or buildings is hit by another player's actor, the",
		"faction's spoken warning and a marker on the minimap (rings at the place, ExposureRadarWidget draws them). As in",
		"the original, the two are one event: one ten-second wait shared by every unit and building, and the warning plays",
		"whenever a marker is admitted.")]
	public sealed class PwAttackAnnouncementInfo : TraitInfo
	{
		public override object Create(ActorInitializer init) => new PwAttackAnnouncement();
	}

	public sealed class PwAttackAnnouncement : INotifyDamage
	{
		internal readonly record struct Marker(WPos Position, int StartTick);

		const int CooldownMs = 10000;

		// The marker: rings shrinking from 6 px over 8 frames of one original tick each, three times: 24 original ticks (Mod
		// change: the original's start at 12 px and repeat for 80 ticks, which crowded the minimap). No new marker within
		// 15 cells of one still showing (the warning still plays), and at most 16 at once.
		const int Frames = 8;
		const int Capacity = 16;
		static readonly int Lifetime = PwTime.Ticks(24);
		static readonly int NearbyDistance = WDist.FromCells(15).Length;
		static readonly Color[] RingColors = [Color.FromArgb(156, 4, 0), Color.Red, Color.FromArgb(255, 97, 8)];

		readonly List<Marker> markers = [];
		long nextAlertTime;

		internal IReadOnlyList<Marker> Markers => markers;

		void INotifyDamage.Damaged(Actor self, AttackInfo e)
		{
			var owner = self.Owner;
			var world = self.World;
			if (owner != world.LocalPlayer || owner.Spectating || e.Damage.Value <= 0 ||
				e.Attacker == null || e.Attacker == world.WorldActor || e.Attacker.Owner == owner)
				return;

			// A hunter fighting the wild creature it hunts (prey fights back) is not an attack on the player: no warning, and
			// the cooldown stays open. A wild creature hitting any other unit or building still warns.
			if (self.TraitOrDefault<PwHunter>()?.Hunting == true && PwHunter.IsPrey(self, e.Attacker))
				return;

			var now = Game.RunTime;
			var position = self.CenterPosition;
			if (now < nextAlertTime || !world.Map.Contains(world.Map.CellContaining(position)))
				return;

			nextAlertTime = now + CooldownMs;
			Game.Sound.PlayNotification(world.Map.Rules, owner, "Speech", "BaseAttack", owner.Faction.InternalName);
			AddMarker(world.WorldTick, position);
		}

		void AddMarker(int tick, WPos position)
		{
			markers.RemoveAll(m => tick - m.StartTick >= Lifetime);
			if (markers.Count == Capacity || markers.Exists(m => Math.Max(
				Math.Abs(m.Position.X - position.X), Math.Abs(m.Position.Y - position.Y)) < NearbyDistance))
				return;

			markers.Add(new Marker(position, tick));
		}

		// The marker's frame at this age, or -1 once it is over.
		internal static int FrameAt(int age) => age < 0 || age >= Lifetime ? -1 : age / PwTime.TicksPerOriginal % Frames;

		internal static int RingCount(int frame) => Math.Min(RingColors.Length, Frames - frame);
		internal static float Radius(int frame, int ring) => (12 - frame - ring) / 2f;
		internal static Color RingColor(int ring) => RingColors[ring];
	}
}
