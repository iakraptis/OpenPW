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
using OpenRA.Effects;
using OpenRA.Graphics;
using OpenRA.Primitives;

namespace OpenRA.Mods.Pw.Effects
{
	// The Wizard's beam while it gathers, builds or repairs, from the Wizard to the bush or building. With Modernized effects
	// (PwDisplaySettings) it is PVFX Foundry's Lightning Whip (mods/pw/vfx/pvfx-foundry, CC0), looping; without, a stand-in
	// for the original's beam, whose art has not been found in the game's files: a drawn jagged line whose bends shift
	// every tick. Read every frame, so the setting applies at once.
	public class ElfLightningBeam : IEffect
	{
		// The whip sheet's frames are 138 x 88 with the pivot at (14, 44): 55 px left of the centre; the lash reaches about
		// 112 px right of the pivot.
		const float PivotToCentre = 55;
		const float Reach = 112;

		readonly World world;
		readonly Actor source;
		readonly Actor target;
		readonly Animation whip;
		bool stopped;
		int age;
		bool removalQueued;

		public bool IsActive => !stopped && IsValid(source) && IsValid(target);

		public ElfLightningBeam(World world, Actor source, Actor target)
		{
			this.world = world;
			this.source = source;
			this.target = target;
			whip = new Animation(world, "pvfx-lightning-whip");
			whip.PlayRepeating("loop");
		}

		public void Stop() => stopped = true;

		public void Tick(World world)
		{
			if (IsActive)
			{
				whip.Tick();
				age++;
				return;
			}

			if (removalQueued)
				return;

			removalQueued = true;
			world.AddFrameEndTask(w => w.Remove(this));
		}

		public IEnumerable<IRenderable> Render(WorldRenderer wr)
		{
			if (!IsActive)
				return Enumerable.Empty<IRenderable>();

			var start = source.CenterPosition + new WVec(0, 0, 512);
			var end = target.CenterPosition + new WVec(0, 0, 256);
			if (world.FogObscures(start) || world.FogObscures(end))
				return Enumerable.Empty<IRenderable>();

			if (PwDisplaySettings.Current.ModernizedEffects)
				return new IRenderable[] { new WhipRenderable(whip.Image, wr.Palette("effect"), start, end, PivotToCentre, Reach, 0.35f, 1.5f) };

			var delta = end - start;
			var horizontalLength = Math.Max(1, delta.HorizontalLength);
			var points = new WPos[6];
			points[0] = start;
			points[^1] = end;
			for (var i = 1; i < points.Length - 1; i++)
			{
				var wave = Math.Sin(age * 0.9 + i * 2.4);
				var displacement = (int)(wave * 240);
				var offset = new WVec(-delta.Y * displacement / horizontalLength,
					delta.X * displacement / horizontalLength, 0);
				points[i] = start + delta * i / (points.Length - 1) + offset;
			}

			return new IRenderable[]
			{
				new LightningRenderable(points, Color.FromArgb(150, 40, 100, 255), 6),
				new LightningRenderable(points, Color.FromArgb(240, 210, 245, 255), 2)
			};
		}

		static bool IsValid(Actor actor) => actor != null && !actor.IsDead && !actor.Disposed && actor.IsInWorld;
	}
}
